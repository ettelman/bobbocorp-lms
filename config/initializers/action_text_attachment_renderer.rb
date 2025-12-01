# config/initializers/action_text_attachment_patch.rb
Rails.application.config.to_prepare do
    ActionText::ContentHelper.module_eval do
      # Match Rails 8’s signature: two args, the second a locals: keyword
      def render_action_text_attachment(attachment, locals: {})
        # Only override for plain ActiveStorage::Blob attachments
        if attachment.attachable.is_a?(ActiveStorage::Blob)
          blob     = attachment.attachable
          # Pull the filename off the HTML node (or fall back to blob.filename)
          filename = attachment.node["filename"].presence || blob.filename.to_s
          # Build a URL that matches /rails/active_storage/blobs/:signed_id/:filename
          url      = rails_blob_url(blob, filename: filename)
  
          # Render the <img> tag directly
          tag.img(
            src:   url,
            alt:   attachment.node["alt"],
            class: attachment.node["class"]
          )
        else
          # Everything else (galleries, embeds, etc) falls back to Rails’s default
          super
        end
      end
    end
  end
  