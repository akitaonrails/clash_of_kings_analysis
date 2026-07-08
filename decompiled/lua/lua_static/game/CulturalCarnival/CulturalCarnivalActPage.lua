--周年倒计时 导航汇总界面
local CulturalCarnivalActPage = class("CulturalCarnivalActPage", function( )
	  return PopupBaseView:create()
end)

function  CulturalCarnivalActPage:ctor()
   self.ctrl = require("game.CulturalCarnival.CulturalCarnivalCtl").getInstance()
end

function CulturalCarnivalActPage:create()
	local view = CulturalCarnivalActPage.new()
	-- CCLoadSprite:call("loadDynamicResourceByName", "")
	Drequire("game.CulturalCarnival.CulturalCarnivalActPage_ui"):create(view, 0)
    view:initNode()
	return view
end

function CulturalCarnivalActPage:initNode( )
	self:refreshUI()
end

function CulturalCarnivalActPage:refreshUI()
	self.data = self.ctrl:getUnLockActLst()
	self.ui:setTableViewDataSource("m_listTableView", self.data)
end

function CulturalCarnivalActPage:tableCellTouched(tab, cell)
    if cell then
		local data = self.data[cell:getIdx() + 1]
		if data then
			local actId = data.actId
			local jump = data.jump
			if jump then
				local temp = string.split(jump,",")
				CCCommonUtilsForLua.jumpToTarget(temp[1],temp[2])
			else
				ActivityController.getInstance():openActUI(actId)
			end

			if string.isNilOrEmpty(actId) == false then
				LogController:postEventLog("LogCulturalCarnivalActPageTouch", {actId = actId})
			end
		end
    end
end

function CulturalCarnivalActPage:onEnter( )
	local actObj = self.ctrl:getActObj();
	if actObj then
		self:setTitleName(actObj:getProperty("name"))
	end
	
	registerScriptObserver(self, self.refreshUI, "CulturalCarnival_refresh")
end

function CulturalCarnivalActPage:onExit( )
    unregisterScriptObserver(self, "CulturalCarnival_refresh")
end

return CulturalCarnivalActPage