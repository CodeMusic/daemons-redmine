# THE COPILOT's door (T-662): every word comes from EUDAIMONIA; nothing is written in Redmine.
class CopilotController < ApplicationController
  before_action :find_project_by_project_id
  before_action :authorize

  # POST /projects/:project_id/copilot/say (JSON): {species?, nickname?, talk?, issue_id?, text}
  def say
    body = { species: params[:species].to_i, nickname: params[:nickname].to_s[0, 30], text: params[:text].to_s[0, 1000],
             context: RedmineDaemonsCopilot::Eudaimonia.context(@project, visible_issue) }
    body[:talk] = params[:talk].to_s if params[:talk].present?
    relay { RedmineDaemonsCopilot::Eudaimonia.call(Net::HTTP::Post, 'say', User.current, body, 120) }
  end

  # GET /projects/:project_id/copilot/talks?issue_id=: the reader's talks about this page
  def talks
    c = RedmineDaemonsCopilot::Eudaimonia.context(@project, visible_issue)
    relay { RedmineDaemonsCopilot::Eudaimonia.call(Net::HTTP::Get, "talks?context=#{CGI.escape("#{c[:kind]}:#{c[:id]}")}", User.current) }
  end

  # GET /projects/:project_id/copilot/talks/:talk: one of the reader's own talks, every line
  def talk
    relay { RedmineDaemonsCopilot::Eudaimonia.call(Net::HTTP::Get, "talks/#{params[:talk]}", User.current) }
  end

  private

  def visible_issue
    return nil if params[:issue_id].blank?
    issue = Issue.visible.find_by(id: params[:issue_id].to_i, project_id: @project.id)
    raise ActiveRecord::RecordNotFound unless issue
    issue
  end

  def relay
    render json: yield
  rescue RedmineDaemonsCopilot::Eudaimonia::Failed => e
    render json: { error: e.message }, status: e.status
  rescue ActiveRecord::RecordNotFound
    render json: { error: l(:notice_file_not_found) }, status: 404
  end
end
