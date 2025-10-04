class UserController < ApplicationController
  def change_organization_and_role
    user = User.find(params[:id])
    new_organization = params[:new_organization]
    new_role = params[:new_role]
    user.change_organization_and_role(new_organization, new_role)
    render json: { message: 'Organization and role changed successfully' }, status: :ok
  end
  private def strong_params = params.permit(:id, :new_organization, :new_role)
end
