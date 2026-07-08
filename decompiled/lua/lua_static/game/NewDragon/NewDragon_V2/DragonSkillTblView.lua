--[[ 
	龙技能
 ]]
local DragonSkillTblView = class("DragonSkillTblView", function ()
	return cc.Layer:create()
end)
DragonSkillTblView.__index = DragonSkillTblView

function DragonSkillTblView:create(uuid, viewSzie)
	local view = DragonSkillTblView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "DragonSkill_face")
	Drequire("game.NewDragon.NewDragon_V2.DragonSkillTblView_ui"):create(view, 0, viewSzie)
	view:initView(uuid)
	return view
end

function DragonSkillTblView:initView(uuid)
	registerTouchHandler(self)
    self:setSwallowsTouches(true)
	self.m_uuid = uuid
	self.curSkill = ""
	self.listOriginalSize = self.ui.m_listNode:getContentSize()
	return true
end

function DragonSkillTblView:onTouchBegan( ... )
	return true
end

function DragonSkillTblView:refreshView( )
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
    local dragonSkill = dragonInfo:call("getSkill")
    local skillTable = string.split(dragonSkill, "|")
	local data = {}
	self.skillTypeTbl={}--技能类型对应列表
    for i=1,#skillTable do
    	local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillTable[i])
    	if skillInfo ~= nil then
			local index = skillInfo:call("getIndex")
			local skillItemId = skillInfo:call("getItemId")
			local skill_type = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", skillItemId, "skill_type")
			--1:初始技能(不设限制) >1:其他技能
			if skill_type ~= "" and skill_type ~= "1" then
				self.skillTypeTbl[skill_type] = 1
			end
    		local unlockLevel = DragonController:call("getDragonSkillUnlockLevel",self.m_uuid,index)
    		data[#data + 1] = {uuid = skillTable[i], dragonUuid = self.m_uuid,order = unlockLevel,rootView = self}
    	end
    end

    local function sortTable(a,b)
	    if a.order == b.order then
			return false
		else
			return a.order < b.order
		end
    end
    table.sort( data, sortTable )
	--套装信息
	local curSuitNum = self:updateSuitView(data)

	if curSuitNum == 0 then
		self.ui.m_listNode:setContentSize(cc.size(self.ui.m_listNode:getContentSize().width, self.listOriginalSize.height + self.ui.m_nodeSuitList:getContentSize().height))
	else
		self.ui.m_listNode:setContentSize(self.listOriginalSize)
	end
	self.ui.m_skillTable:setViewSize(self.ui.m_listNode:getContentSize())
	self.ui:setTableViewDataSource("m_skillTable", data)
	self.ui.m_skillTable:setPosition(ccp(0, 0))
	--164852={0}当前技能
	self.ui.m_titleTxt:setString(getLang("164852", CCCommonUtilsForLua:call("getNameById", dragonInfo:call("getBaseId"))))

	
end

--顶部套装列表
function DragonSkillTblView:updateSuitView(data)
	self.arrSuitId = {}
	for i, v in ipairs(data) do
		local info = data[i]
		local skillId = ""
		local skillInfo = DragonController:call("getDragonSkillInfoByUuid", info.uuid)
		if skillInfo then
			skillId = skillInfo:call("getItemId")
		else
			skillId = info.modelData.skillId
		end

		local needAdd = true
		local SPECIAL_INDEX = 7
		local skillIndex = skillInfo and skillInfo:call("getIndex") or 0
		if skillIndex == SPECIAL_INDEX then --特殊技能，需要花钱激活CD的
			local dragonInfo = DragonController:call("getDragonInfoByUuid",info.dragonUuid)
			local leftTime = dragonInfo and (dragonInfo:call("getSkill8EndTime") - getTimeStamp()) or 0
			if leftTime <= 0 then --激活中
				needAdd = false
			end
		end

		if needAdd == true then
			--技能套装ID
			local dragonSkillSuitId = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_id")
			local dragonSkillSuitName = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_name")
			local dragonSkillSuitIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_skill", skillId, "dragon_skill_suit_icon")
			--Dprint(dragonSkillSuitId)
			if dragonSkillSuitId ~= nil and dragonSkillSuitId ~= "" then
				local isFind = false
				for j, v1 in ipairs(self.arrSuitId) do
					if self.arrSuitId[j].suitId == dragonSkillSuitId then --如果已经存在穿戴的相同套装，则num + 1
						self.arrSuitId[j].suitNum = self.arrSuitId[j].suitNum + 1
						isFind = true
						break
					end
				end

				--没有找到则加到数组中
				if not isFind then
					table.insert(self.arrSuitId, {
						suitId = dragonSkillSuitId,
						suitName = dragonSkillSuitName,
						suitIcon = dragonSkillSuitIcon,
						suitNum = 1
					})
				end
			end
		end
	end
	local CELL_W = 90
	local CELL_H = 110
	local curSuitNum = #self.arrSuitId
	if curSuitNum == 0 then
		self.ui.m_nodeAllSuit:setVisible(false)
	elseif curSuitNum <= 5 then
		self.ui.m_nodeAllSuit:setVisible(true)
		self.ui.m_nodeSuitList:setContentSize(cc.size(curSuitNum*CELL_W + 1, CELL_H)) --加1是不让tableview滚动
	else
		self.ui.m_nodeAllSuit:setVisible(true)
		self.ui.m_nodeSuitList:setContentSize(cc.size(490, CELL_H))
	end
	self.ui.m_suitTable:setViewSize(self.ui.m_nodeSuitList:getContentSize())
	self.ui:setTableViewDataSource("m_suitTable", self.arrSuitId)
	self.ui.m_suitTable:setPosition(ccp(0, 0))
	return curSuitNum
end

function DragonSkillTblView:onClickSkillList()
    local viewSize = self:getContentSize()
    local view = Drequire("game.NewDragon.DragonSkillList_New"):create(viewSize)
    self:addChild(view)
end

function DragonSkillTblView:onPopupReturnClick()
	self:call("closeSelf")
end

function DragonSkillTblView:onEnter()
	 LuaScriptGuideController:getInstance():addUI("DragonSkill_INF_4", self.ui.m_popupReturnBtn)
	registerScriptObserver(self, self.refreshView, "dragonSkill_refresh_view")
	registerScriptObserver(self, self.refreshView, MSG_REFREASH_TOOL_DATA)
	self:refreshView()
end
function DragonSkillTblView:onExit( )
	unregisterScriptObserver(self, "dragonSkill_refresh_view")
	unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
	CCSafeNotificationCenter:call("postNotification", "msg_dragon_refresh_power")
end

return DragonSkillTblView
