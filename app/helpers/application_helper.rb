module ApplicationHelper
  include ActionView::Helpers::UrlHelper
  include ActionView::Helpers::AssetUrlHelper
  
  def enrolled?
    return false unless user_signed_in?
    return false unless @course
    return true if current_user == @course.instructor
    @enrollment.present? && @enrollment.valid_for_access?
  end

  # Generate a direct ActiveStorage blob URL with filename
  # This format ensures that images render correctly in ActionText content
  def direct_blob_url(blob)
    return "" unless blob&.is_a?(ActiveStorage::Blob)
    
    # Instead of using the helpers, construct the URL in a way that works reliably
    # for both development and production environments
    
    # Method 1: Try Rails.application.routes.url_helpers with explicit host
    begin
      host = Rails.application.config.action_controller.default_url_options&.fetch(:host, nil) ||
             Rails.application.config.action_mailer.default_url_options&.fetch(:host, nil) ||
             request&.host_with_port ||
             "localhost:3000"
             
      return Rails.application.routes.url_helpers.rails_blob_url(
        blob, 
        host: host,
        disposition: blob.content_type.start_with?('image/') ? "inline" : "attachment"
      )
    rescue => e
      Rails.logger.error("Method 1 error in direct_blob_url: #{e.message}")
    end
    
    # Method 2: Try direct construction with signed_id
    begin
      signed_id = blob.signed_id
      filename = CGI.escape(blob.filename.to_s)
      disposition = blob.content_type.start_with?('image/') ? "inline" : "attachment"
      
      # Use either a relative path (works in most cases) or a fully qualified URL if host is known
      if defined?(request) && request.present?
        host_with_protocol = request.protocol + request.host_with_port
        return "#{host_with_protocol}/rails/active_storage/blobs/redirect/#{signed_id}/#{filename}?disposition=#{disposition}"
      else
        return "/rails/active_storage/blobs/redirect/#{signed_id}/#{filename}?disposition=#{disposition}"
      end
    rescue => e
      Rails.logger.error("Method 2 error in direct_blob_url: #{e.message}")
    end
    
    # Method 3: Fallback to the most basic variant of the URL
    begin
      return "/rails/active_storage/blobs/#{blob.key}/#{CGI.escape(blob.filename.to_s)}"
    rescue => e
      Rails.logger.error("Method 3 error in direct_blob_url: #{e.message}")
    end
    
    # Ultimate fallback: if all else fails, return the service_url directly
    blob.service_url rescue ""
  end

  # Render ActionText content with proper image handling
  # This method adds the filename attribute to action-text-attachment tags if missing
  def render_rich_text(content)
    return "" unless content&.body.present?
    
    # Get the HTML from ActionText
    html = content.body.to_html
    
    # Process the HTML to fix attachment URLs using Nokogiri
    require 'nokogiri'
    doc = Nokogiri::HTML.fragment(html)
    
    # Fix action-text-attachment elements that are missing the filename attribute
    doc.css('action-text-attachment').each do |element|
      # Skip if filename is already present
      next if element['filename'].present?
      
      sgid = element['sgid']
      next unless sgid.present?
      
      begin
        # Try to find the attachment using the sgid
        attachment = GlobalID::Locator.locate_signed(sgid)
        
        # Get the blob
        blob = nil
        if attachment.is_a?(ActiveStorage::Blob)
          blob = attachment
        elsif attachment.respond_to?(:blob)
          blob = attachment.blob
        elsif attachment.respond_to?(:attachable) && attachment.attachable.is_a?(ActiveStorage::Blob)
          blob = attachment.attachable
        end
        
        next unless blob.is_a?(ActiveStorage::Blob)
        
        # Add the missing attributes to the element
        element['filename'] = blob.filename.to_s
        element['content-type'] = blob.content_type
        element['byte-size'] = blob.byte_size.to_s
        
        # Also update the rich text record in the database to fix it permanently
        if defined?(request) && request.present?
          # Schedule the update to avoid blocking the request
          ActionText::RichText.where(record_type: content.record_type, record_id: content.record_id, name: content.name).first.update_column(:body, doc.to_html)
        end
      rescue => e
        Rails.logger.error("Error fixing action-text-attachment: #{e.message}")
      end
    end
    
    # Return the processed HTML, which will now include filename attributes where needed
    doc.to_html.html_safe
  end

  # Extract and display attachments from ActionText content separately
  # This provides a standalone list of attachments below the main content
  def render_attachments_from_rich_text(content)
    return "" unless content&.body.present?
    return "" unless content.body.attachments.any?
    
    html = ""
    
    content.body.attachments.each do |attachment|
      blob = nil
      
      # Handle different types of attachments
      if attachment.is_a?(ActiveStorage::Blob)
        blob = attachment
      elsif attachment.respond_to?(:blob)
        blob = attachment.blob
      elsif attachment.respond_to?(:attachable) && attachment.attachable.is_a?(ActiveStorage::Blob)
        blob = attachment.attachable
      end
      
      next unless blob.is_a?(ActiveStorage::Blob)
      
      # Use the direct blob URL helper to ensure images render correctly
      img_url = direct_blob_url(blob)
      
      html += <<~HTML
        <div class="attachment-container mb-4">
          <figure class="attachment attachment--preview bg-gray-700 p-2 rounded-lg">
            <img src="#{img_url}" alt="#{blob.filename}" class="attachment__img rounded-lg" 
                 style="max-width: 100%; height: auto; display: block; margin: 0 auto;" loading="lazy" />
            <figcaption class="attachment__caption text-center text-gray-400 text-sm mt-2">
              <span class="attachment__name">#{blob.filename}</span>
              <span class="attachment__size">(#{number_to_human_size(blob.byte_size)})</span>
            </figcaption>
          </figure>
        </div>
      HTML
    end
    
    html.html_safe
  end
end

