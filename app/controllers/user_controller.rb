class UserController < ApplicationController
  def edit_organization_and_role
    @user = User.find(params[:id])
  end

  def change_organization_and_role
    user = User.find(params[:id])
    new_organization = params[:new_organization]
    new_role = params[:new_role]
    user.change_organization_and_role(new_organization, new_role)
    redirect_to "/users/#{user.id}/edit_organization_and_role", notice: 'Organization and role changed successfully'
  end
  private def strong_params = params.permit(:id, :new_organization, :new_role)
end
