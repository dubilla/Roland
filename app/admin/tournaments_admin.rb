Trestle.resource(:tournaments) do
  menu do
    item :tournaments, icon: "fa fa-star"
  end

   table do
     column :name
     column :starts_at
     column :locked
     column :draw do |tournament|
       if tournament.slots.empty?
         link_to "Paste in the draw", main_app.new_tournament_draw_path(tournament)
       else
         link_to "View draw", main_app.tournament_path(tournament)
       end
     end
     column :created_at, align: :center
     actions
   end

   form do |tournament|
     text_field :name
     datetime_field :starts_at, label: "Starts at (ET)"
     check_box :locked

     #row do
       #col(xs: 6) { datetime_field :updated_at }
       #col(xs: 6) { datetime_field :created_at }
     #end
   end

  # By default, all parameters passed to the update and create actions will be
  # permitted. If you do not have full trust in your users, you should explicitly
  # define the list of permitted parameters.
  #
  # For further information, see the Rails documentation on Strong Parameters:
  #   http://guides.rubyonrails.org/action_controller_overview.html#strong-parameters
  #
   params do |params|
     params.require(:tournament).permit(:name, :starts_at, :locked)
   end
end
