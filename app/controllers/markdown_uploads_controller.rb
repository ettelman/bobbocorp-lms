class MarkdownUploadsController < ApplicationController
  before_action :authenticate_user!
  
  MAX_UPLOAD_SIZE = 5.megabytes
  ALLOWED_CONTENT_TYPES = %w[image/png image/jpeg image/gif image/webp].freeze
  
  # POST /markdown_uploads
  def create
    Rails.logger.debug "MarkdownUploadsController#create called"
    Rails.logger.debug "Received file: #{params[:file].inspect}"
    
    uploaded_file = params[:file]

    # Check if a file was uploaded
    unless uploaded_file.present?
      Rails.logger.error "No file uploaded"
      return render json: { success: 0, error: "No file uploaded" }, status: :bad_request
    end

    unless ALLOWED_CONTENT_TYPES.include?(uploaded_file.content_type)
      Rails.logger.error "Unsupported content type: #{uploaded_file.content_type}"
      return render json: { success: 0, error: "Only image uploads are allowed" }, status: :unprocessable_entity
    end

    if uploaded_file.size.to_i > MAX_UPLOAD_SIZE
      Rails.logger.error "File too large: #{uploaded_file.size}"
      return render json: { success: 0, error: "File is too large (max 5MB)" }, status: :unprocessable_entity
    end
    
    begin
      # Attach the file to a blob
      blob = ActiveStorage::Blob.create_and_upload!(
        io: uploaded_file.tempfile,
        filename: uploaded_file.original_filename,
        content_type: uploaded_file.content_type
      )
      
      # Generate a URL for the blob
      url = url_for(blob)
      Rails.logger.info "File uploaded successfully. URL: #{url}"
      
      # Return the URL for the editor to use
      render json: { 
        success: 1, 
        file: { 
          url: url,
          name: blob.filename.to_s,
          size: blob.byte_size
        }
      }
    rescue => e
      Rails.logger.error "Error uploading file: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
      render json: { success: 0, error: e.message }, status: :unprocessable_entity
    end
  end
end 
