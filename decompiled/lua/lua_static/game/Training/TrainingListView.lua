local TrainingListView = class("TrainingListView", 
	function() 
		return PopupBaseView:create() 
	end
)
TrainingListView.__index = TrainingListView

function TrainingListView:create()
	MyPrint("-------call TrainingListView:create -----")
	local view = TrainingListView.new()
	
	return view

	-- end
end



return TrainingListView
