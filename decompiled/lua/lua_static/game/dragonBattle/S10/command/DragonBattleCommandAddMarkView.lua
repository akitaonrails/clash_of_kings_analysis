-- 巨龙S10 添加标记
local DragonBattleCommandAddMarkView = class("DragonBattleCommandAddMarkView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleCommandAddMarkView:create(param)
	CCLoadSprite:call("loadDynamicResourceByName", "allianceMark_icons_face")
	local view = DragonBattleCommandAddMarkView.new()
	Drequire("game.dragonBattle.S10.command.DragonBattleCommandAddMarkView_ui"):create(view, 1)
	if view:initView(param) then
		return view
	end
end

function DragonBattleCommandAddMarkView:initView(param)
	self.m_data = dictToLuaTable(param)
	if param:objectForKey("point") then
        self.point = param:objectForKey("point"):getValue()
    end
	if not self.point then
        return false
    end

	self.mark = 0

	local function TouchEvent(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)

	self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
	self.CellType = self.dbs10Ctrl.ChooseCellType
	self.ui.m_lblTime1:setString("H")
	self.ui.m_lblTime2:setString("M")
	self.ui.m_lblTime3:setString("S")

	self.backParam = {
		key = "addTips"
	}
	self.m_editBox = self.dbs10Ctrl:initEditBox(self.ui.m_editNode, 3, getLang("52525398"), false, 20, self.backParam)
	self.m_editBox1 = self.dbs10Ctrl:initEditBox(self.ui.m_editNode1, 1, 0, false, 20, nil, 24)
	self.m_editBox2 = self.dbs10Ctrl:initEditBox(self.ui.m_editNode2, 1, 0, false, 20, nil, 60)
	self.m_editBox3 = self.dbs10Ctrl:initEditBox(self.ui.m_editNode3, 1, 0, false, 20, nil, 60)

	if CCCommonUtilsForLua:isFunOpenByKey("dc_complete_mark") then
		self.ui.m_nodeTips:setVisible(true)
		self.ui.m_nodeTime:setVisible(true)
	end
	self:updateLbPos()
	
	self:updateData()
	self:checkMarkStatus()
	return true
end

local DBTerritorialWarCarriageController = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCarriageController")
function DragonBattleCommandAddMarkView:updateLbPos()
	local point = WorldController:call('getPointByIndex', self.point)
	if not string.isNilOrEmpty(self.m_data.carriageUuid) then
        point = DBTerritorialWarCarriageController.getInstance():getDBTWCarriagePos(nil,self.m_data)
    end
	self.ui.m_lblPos:setString("x: "..point.x.."   y: "..point.y)
	self.ui.m_lblBuildName:setString(self.dbs10Ctrl:getBuildNameByPointPos(point))
	self.ui.m_lblBuildName:setPositionX(self.ui.m_lblPos:getPositionX()-self.ui.m_lblPos:getContentSize().width - 10)
end

function DragonBattleCommandAddMarkView:checkMarkStatus()
	self.buildMarkData = self.dbs10Ctrl.buildMarkData
	local allianceId = PlayerInfoController:getAllianceId()
	local markData = self.buildMarkData[tostring(self.point)]
	if markData and atoi(markData.mark) > 0 and markData.allianceId == allianceId then
		self.ui.m_deleteBtnNode:setVisible(true)
		self.ui.m_btnConfirm:setEnabled(true)
		self:afterChooseMark({index=atoi(markData.mark), isSelected=1})
	else
		self.ui.m_deleteBtnNode:setVisible(false)
		self.ui.m_btnConfirm:setEnabled(true)
	end
end

function DragonBattleCommandAddMarkView:updateData()
	self.sourceData = {}
	for k, v in ipairs(self.dbs10Ctrl.MarkPicArr or {}) do
		local tmp = {
			type = self.CellType.AddMark,
			pic = utils.getSafeSpriteFrame(v, "blankFrame.png"),
			isSelected = 0,
			index = k,
		}
		table.insert(self.sourceData, tmp)
	
	end

	self.ui:setTableViewDataSource("m_listTableView", self.sourceData)
end

function DragonBattleCommandAddMarkView:afterChooseMark(tbl)
	for k, v in ipairs(self.sourceData) do
		v.isSelected = v.index == atoi(tbl.index) and 1 or 0
	end
	self.mark = atoi(tbl.index)

	local offset = self.ui.m_listTableView:getContentOffset()
	self.ui.m_listTableView:reloadData()
	self.ui.m_listTableView:setContentOffset(offset)
end

function DragonBattleCommandAddMarkView:afterIputTips(tbl)
	if tbl.key == self.backParam.key then
		self.ui.btnTimeBlock:setVisible(self.m_editBox:getText() == "")
	end
end

function DragonBattleCommandAddMarkView:onEnterFrame(dt)
	if not string.isNilOrEmpty(self.m_data.carriageUuid) then
       self:updateLbPos()
    end
end

function DragonBattleCommandAddMarkView:onEnter( )
	local function update (dt) self:onEnterFrame(dt) end
	self.m_entryId = self:getScheduler():scheduleScriptFunc(update, 1.0, false)
	gNotifierCenter:listen("MsgDragonBattleAddMarkFinish", self.afterChooseMark, self)
	gNotifierCenter:listen("MsgDragonBattleS10EidtBoxBackParam", self.afterIputTips, self)
end

function DragonBattleCommandAddMarkView:onExit( )
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	gNotifierCenter:ignoreScope(self)
end

function DragonBattleCommandAddMarkView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchLayer, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleCommandAddMarkView:onTouchMoved(x, y)
	
end

function DragonBattleCommandAddMarkView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:onCloseButtonClick()
end

function DragonBattleCommandAddMarkView:onCloseButtonClick()
	self.m_editBox:unregisterScriptEditBoxHandler()
	self.m_editBox1:unregisterScriptEditBoxHandler()
	self.m_editBox2:unregisterScriptEditBoxHandler()
	self.m_editBox3:unregisterScriptEditBoxHandler()
	self:call("closeSelf")
end

function DragonBattleCommandAddMarkView:onClickConfirm()
	local note = self.m_editBox:getText()
	local hour = atoi(self.m_editBox1:getText())
	local min = atoi(self.m_editBox2:getText())
	local sec = atoi(self.m_editBox3:getText())
	if hour > 24 or min > 60 or sec > 60 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("176259"), 3, 0, true)
		return
	end
	if self.mark < 1 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525408"), 3, 0, true)
		return
	end
	local cutdown = (hour * 3600 + min * 60 + sec) * 1000
	self:onCloseButtonClick()
	self.dbs10Ctrl:reqCommandMark(self.point, note, self.mark, cutdown, self.m_data.carriageUuid)
end

function DragonBattleCommandAddMarkView:onClickCancel()
	local function confirm()
		self.dbs10Ctrl:reqCommandMark(self.point, "", 0, nil, self.m_data.carriageUuid)
		self:onCloseButtonClick()
	end
	YesNoDialog:show(getLang("52525404"), confirm)
end

function DragonBattleCommandAddMarkView:onClickTimeBlock()
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525409"), 3, 0, true)
end

return DragonBattleCommandAddMarkView