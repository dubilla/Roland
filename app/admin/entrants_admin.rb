Trestle.resource(:entrants) do
  menu do
    item :entrants, icon: "fa fa-star"
  end

   table do
     column :name
     column :seed
     column :tournament
     actions
   end
end
