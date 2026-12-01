# THE TIINY's door (T-661): every answer comes from EUDAIMONIA; the one thing written here is the note a reader accepts.
# The Tiiny thinks for minutes, so an asking returns a job at once and the page comes back for it (`job`).
class TiinyController < ApplicationController
  before_action :find_issue, only: [:flesh, :accept]
  before_action :find_project_by_project_id, only: [:ask]
  before_action :authorize, except: [:job]
  before_action :require_login, only: [:job]
  accept_api_auth :job

  # POST /issues/:id/tiiny/flesh (JSON): starts the Tiiny's DRAFT, written nowhere
  def flesh
    relay { RedmineDaemonsTiiny::Eudaimonia.post('flesh', RedmineDaemonsTiiny::Eudaimonia.ticket_or_words(@issue), User.current) }
  end

  # POST /issues/:id/tiiny/accept: the reader's own words (the draft as they left it) added as their note
  def accept
    note = params[:note].to_s.strip
    if note.blank?
      flash[:error] = l(:notice_tiiny_nothing_to_add)
    else
      @issue.init_journal(User.current, note)
      flash[:notice] = @issue.save ? l(:notice_tiiny_added) : @issue.errors.full_messages.join(', ')
    end
    redirect_to issue_path(@issue)
  end

  # GET /projects/:project_id/tiiny: the page; POST (JSON): starts an answer to the question
  def ask
    return unless request.post?
    question = params[:question].to_s.strip[0, 600]
    return render(json: { error: l(:text_tiiny_ask_placeholder) }, status: 400) if question.blank?
    relay { RedmineDaemonsTiiny::Eudaimonia.post('ask', { project: @project.identifier, question: question }, User.current) }
  end

  # GET /tiiny/jobs/:job (JSON): how the asking stands; EUDAIMONIA shows a job only to the one who started it. An answer's
  # tickets come back with the Redmine issues they are, for links.
  def job
    return render(json: { error: 'no such job' }, status: 404) unless params[:job].to_s.match?(/\A[0-9a-f]{24}\z/)
    relay do
      v = RedmineDaemonsTiiny::Eudaimonia.get("job/#{params[:job]}", User.current)
      cited = v.dig('result', 'answer', 'cited') || []
      v['links'] = RedmineDaemonsTiiny::Eudaimonia.issues_for(cited).transform_values { |id| issue_path(id) } if cited.any?
      v
    end
  end

  private

  def relay
    render json: yield
  rescue RedmineDaemonsTiiny::Eudaimonia::Failed => e
    render json: { error: e.message }, status: 502
  end
end
