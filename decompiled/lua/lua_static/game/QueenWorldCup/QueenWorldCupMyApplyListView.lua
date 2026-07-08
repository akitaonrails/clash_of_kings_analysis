
local QueenWorldCupMyApplyListView = class("QueenWorldCupMyApplyListView",
	function() 
		return PopupBaseView:create() 
	end
)
QueenWorldCupMyApplyListView.__index = QueenWorldCupMyApplyListView

local qwcCtl = require("game.QueenWorldCup.QueenWorldCupController").getInstance()

function QueenWorldCupMyApplyListView:create(params)
    local view = QueenWorldCupMyApplyListView.new()
    Drequire("game.QueenWorldCup.QueenWorldCupMyApplyListView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    else
    	return nil
    end
end

function QueenWorldCupMyApplyListView:initView(params)
	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end

    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self.ui.m_titleLabel:setString(getLang("108742"))
	-- qwcCtl:requestData(QUEENWORLDCUPCMD.MYAPPLY)

	-- test begin-- 
	local data = {
		{
			cellType = QUEENWORLDCUPTEAMCELLTYPE.APPLY,
			country = "PH",
			createTime = 1568281964,
			tuuid = "909b1c84f62e47b19eb20f29c0110e3f",
			icon = "g008",
			tname = "hello_java2",
			language = "zh_CN",
			type = "g:f",
			memberNum = 2,
			serverId = 42,
			vanishTime = 1576057964,
			approveNum = 2
		}, 
		{
			cellType = QUEENWORLDCUPTEAMCELLTYPE.APPLY,
			country = "CN",
			createTime = 1568281892,
			tuuid = "b8e69e0fbeda4c859ef2d809d33d94a6",
			icon = "g050",
			tname = "hello_java1",
			language = "zh_CN",
			type = "g:f",
			memberNum = 1,
			serverId = 42,
			vanishTime = 1576057892,
			approveNum = 0
		}	
	}
	self.ui:setTableViewDataSource("m_listTableView", data)
	-- test end-- 

	return true
end

function QueenWorldCupMyApplyListView:onCloseButtonClick()
	self:doCloseAction()
end

function QueenWorldCupMyApplyListView:doCloseAction()
	PopupViewController:call("removePopupView", self)
end

function QueenWorldCupMyApplyListView:refreshData()
	self.ui.m_lblTeamNum:setString(getLang("132101") .. #qwcCtl.m_myApplyTeamList .. "/ " .. #qwcCtl.m_myApplyTeamList)
	self.ui:setTableViewDataSource("m_listTableView", qwcCtl.m_myApplyTeamList)
end

function QueenWorldCupMyApplyListView:onEnter()
	registerScriptObserver(self, self.refreshData, "QUEENWORLDCUP_INFO_COMMAND")
end

function QueenWorldCupMyApplyListView:onExit()
	unregisterScriptObserver(self, "QUEENWORLDCUP_INFO_COMMAND")
end

function QueenWorldCupMyApplyListView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function QueenWorldCupMyApplyListView:onTouchMoved(x, y)

end

function QueenWorldCupMyApplyListView:onTouchEnded(x, y)
	if ( (not isTouchInside(self.ui.m_touchLayer, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

return QueenWorldCupMyApplyListView