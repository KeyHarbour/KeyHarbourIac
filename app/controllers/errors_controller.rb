class ErrorsController < ApplicationController
  allow_unauthenticated_access

  layout "errors"

  def e403_invite
    render status: :forbidden
  end

  def e403
    render status: :forbidden
  end

  def feature403
    render status: :forbidden
  end
end
