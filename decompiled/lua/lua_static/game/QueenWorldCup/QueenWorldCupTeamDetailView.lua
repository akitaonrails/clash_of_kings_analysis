
local QueenWorldCupTeamDetailView = class("QueenWorldCupTeamDetailView",
	function() 
		return PopupBaseView:create() 
	end
)
QueenWorldCupTeamDetailView.__index = QueenWorldCupTeamDetailView

local qwcCtl = require("game.QueenWorldCup.QueenWorldCupController").getInstance()

function QueenWorldCupTeamDetailView:create(params)
    local view = QueenWorldCupTeamDetailView.new()
    Drequire("game.QueenWorldCup.QueenWorldCupTeamDetailView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    else
    	return nil
    end
end

function QueenWorldCupTeamDetailView:initView(params)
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

	self.ui.m_btnJoin:setVisible(false)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnJoin, getLang("350184"))
	self.m_params = params
	self.m_config = {
		[QUEENWORLDCUPTEAMMEMBEROP.CHECK] = {data = qwcCtl.m_otherTeamData.members or {}, isVisible = true, title = "", teamUUID = qwcCtl.m_otherTeamData.tuuid, tname = qwcCtl.m_otherTeamData.tname},
		[QUEENWORLDCUPTEAMMEMBEROP.REMOVE] = {data = qwcCtl.m_ownTeamData.members or {}, isVisible = false, title = "", teamUUID = qwcCtl.m_ownTeamData.tuuid, tname = qwcCtl.m_ownTeamData.tname},
		[QUEENWORLDCUPTEAMMEMBEROP.TRANSFER] = {data = qwcCtl.m_ownTeamData.members or {}, isVisible = false, title = "", teamUUID = qwcCtl.m_ownTeamData.tuuid, tname = qwcCtl.m_ownTeamData.tname},
		[QUEENWORLDCUPTEAMMEMBEROP.AGREE] = {data = qwcCtl.m_ownTeamData.approve or {}, isVisible = false, title = "", teamUUID = qwcCtl.m_ownTeamData.tuuid, tname = qwcCtl.m_ownTeamData.tname},
	}
	self.teamUUID = self.m_config[self.m_params.opType].teamUUID
	if self.m_params.opType == QUEENWORLDCUPTEAMMEMBEROP.CHECK then
		qwcCtl:requestData(QUEENWORLDCUPCMD.TEAMINFO, {teamUUID = self.teamUUID})
	else
		self:refreshData()
	end
	
	return true
end

function QueenWorldCupTeamDetailView:adaptLabelPos()
	self.ui.m_lblNum:setVisible(false)
	self.ui.m_lblKingId:setPositionX(57)
	self.ui.m_lblNickName:setPositionX(172)
	self.ui.m_lblPower:setPositionX(344)
end

function QueenWorldCupTeamDetailView:onClickJoin()
	qwcCtl:requestData(QUEENWORLDCUPCMD.APPLY, {teamUUID = self.m_data.tuuid})
	self:doCloseAction()
end

function QueenWorldCupTeamDetailView:doCloseAction()
	PopupViewController:call("removePopupView", self)
end

function QueenWorldCupTeamDetailView:onEnter()
	registerScriptObserver(self, self.refreshData, "QUEENWORLDCUP_INFO_COMMAND")
end

function QueenWorldCupTeamDetailView:onExit()
	unregisterScriptObserver(self, "QUEENWORLDCUP_INFO_COMMAND")
end

function QueenWorldCupTeamDetailView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function QueenWorldCupTeamDetailView:onTouchMoved(x, y)

end

function QueenWorldCupTeamDetailView:onTouchEnded(x, y)
	if ( (not isTouchInside(self.ui.m_touchLayer, x, y)) and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) ) then
		self:doCloseAction()
	end
end

function QueenWorldCupTeamDetailView:onCloseButtonClick()
	self:doCloseAction()
end

function QueenWorldCupTeamDetailView:insertDataWithOp(tbl,op)
	for k, v in pairs(tbl) do
		v.op = op
		v.tuuid = self.teamUUID
	end
	return tbl
end

function QueenWorldCupTeamDetailView:refreshData()
	local config = self.m_config[self.m_params.opType]
	self.m_data = self:insertDataWithOp(config.data, self.m_params.opType)
	self.ui.m_btnJoin:setVisible(config.isVisible)
	self.ui.m_titleLabel:setString(getLang(config.title))
	self.ui.m_lblTeamName:setString(config.tname)
	self.ui.m_lblTeamNum:setString( #self.m_data .. "/" .. 40)

	-- test begin --
	local data = utils.jsonDecode([[{
		"pic": "g008",
		"picVer": 1000068,
		"svipLevel": 10,
		"sid": 42,
		"allianceId": "966794cf379e4cfa953c4549d22a1951",
		"vipEndTime": 1566459117659,
		"uid": "343239989000495",
		"vipLevel": 0,
		"picfraId": "",
		"crossFightSrcServerId": -1,
		"offLineTime": 1568282696973,
		"gmFlag": 1,
		"name": "种田勿扰007",
		"allianceName": "newbron",
		"rank": 5,
		"power": 343905032,
		"abbr": "new",
		"lang": "zh_CN",
		"mainBuildingLevel": 36,
		"op": 2,
	}]])
	table.insert( self.m_data, #self.m_data+1, data )
	-- test end --

	if self.m_params.opType == QUEENWORLDCUPTEAMMEMBEROP.CHECK then
		local TableViewSmoker = Drequire("Editor.TableViewSmoker")
		TableViewSmoker:createView(self.ui, "m_listTableView", "game.QueenWorldCup.QueenWorldCupTeamMemberInfoCell", 1, 1, "QueenWorldCupTeamMemberInfoCell")
	end
	
    self.ui:setTableViewDataSource("m_listTableView", self.m_data)
	local offset = nil
	if self.ui.m_listTableView then
		offset = self.ui.m_listTableView:getContentOffset()
	end
	if offset then
		self.ui.m_listTableView:setContentOffset(offset)
	end
end

return QueenWorldCupTeamDetailView