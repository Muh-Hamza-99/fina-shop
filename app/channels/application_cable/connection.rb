module ApplicationCable
  # Merchants (admin) and storefront visitors can both connect. Turbo stream names are signed,
  # so a page can only subscribe to streams the server rendered for it.
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = Session.find_by(id: cookies.signed[:session_id])&.user
    end
  end
end
