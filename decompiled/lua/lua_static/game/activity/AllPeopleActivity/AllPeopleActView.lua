----------------
--全民活动 界面
----------------
local AllPeopleActView = class("AllPeopleActView", function( )
	return PopupBaseView:create()
end)


function AllPeopleActView:ctor(actId)
    CCLoadSprite:call("loadDynamicResourceByName", "AllPeopleAct_face")
	Drequire("game.activity.AllPeopleActivity.AllPeopleActView_ui"):create(self, 0)
	self.actId = actId

	self.controller = require("game.activity.AllPeopleActivity.AllPeopleActCtr").getInstance()
	self:initBase()
	self.controller:reqData()
end

function AllPeopleActView:create(actId)
	local node = AllPeopleActView.new(actId)
	if node:initNode() then return node end
end

function AllPeopleActView:initNode( )
	return true
end

function AllPeopleActView:initBase()
	
end
function AllPeopleActView:refreshUI()   
    self.ui:setTableViewDataSource("m_listTableView",self.controller.data )
end
function AllPeopleActView:onEnter()
	registerScriptObserver(self, self.refreshUI, "AllPeopleActView_refresh")
end

function AllPeopleActView:onExit()
	unregisterScriptObserver(self, "AllPeopleActView_refresh")
end


function AllPeopleActView:tableCellTouched(tab, cell)
	if cell then
		local actId = cell:getActId()
		PopupViewController:call("removePopupView", self)
		--跳转相应活动界面
		if actId == "1" then
			-- 节日活动
			local fesId = require("game.FestivalActivities.FestivalActivitiesController").getInstance():getOpenFestivalId()
			require("game.FestivalActivities.FestivalActivitiesHelper").openFestivalView(fesId)
		else
			ActivityController.getInstance():openActUI(actId)
		end
	end
end
function AllPeopleActView:onCloseButtonClick()
	-- body
	PopupViewController:call("removePopupView", self)
end
return AllPeopleActView
