DragonChangeSkillView = class("DragonChangeSkillView", function()
        return PopupBaseView:create()
    end
)
DragonChangeSkillView.__index = DragonChangeSkillView

local DragonSkillState = {
	Idle = 1, -- 空闲
	Using = 2, -- 装备中	
}

local DragonChangeSkill_Cell_Height = 85
local DragonChangeSkill_Cell_Width = 520
local DragonChangeSkillCellSize = CCSize(520, 85)
local selectSkillId = ""
------------------------------------------ DragonChangeSkillCell Start --------------------------------------------
local DragonChangeSkillCell = class("DragonChangeSkillCell", function()
    return cc.Layer:create()
end)

function DragonChangeSkillCell:create(param)
    local ret = DragonChangeSkillCell.new()
    if ret:init(param) == false then
    	return nil
    end
    return ret
end

function DragonChangeSkillCell:init(param)
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonUpgradeSkillCell.ccbi"
	local  proxy = cc.CCBProxy:create()
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("DragonChangeSkillCell loadccb error")
		return false
	end
	self:setContentSize(CCSizeMake(DragonChangeSkill_Cell_Width, DragonChangeSkill_Cell_Height))
	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	--初始化界面
	self.m_skillId = param.skillId
	self.m_clickArea = param.clickArea
	self:setData(param)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	self:setTouchEnabled(true)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self:setTouchEnabled(true)
  	self:registerScriptTouchHandler(touchHandle)
  	self:setSwallowsTouches(false)
	return true
end

function DragonChangeSkillCell:setData(param)
	self.m_skillId = param.skillId
	local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_skillId))
	if skillInfo == nil then
		return
	end
	self.m_yesSprite:setVisible(false)
	if self.m_skillId == selectSkillId then
		self.m_yesSprite:setVisible(true)
	end

	local pic = skillInfo:call("getPic")
	local sF = CCLoadSprite:call("getSF",pic)
	if sF == nil then
		pic = "dragon_skill_1.png"
	end
	local quality = skillInfo:call("getQuality")
	local sprBg = CCLoadSprite:createSprite(CCCommonUtilsForLua:call("getToolBgByColor", tonumber(quality))) --
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 70, true)
	local spr = CCLoadSprite:createSprite(pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 65, true)
	self.m_picNode:removeAllChildren()
	self.m_picNode:addChild(sprBg)
	self.m_picNode:addChild(spr)

	local name = skillInfo:call("getName")
	local level = skillInfo:call("getLevel")
	name = name.." Lv."..tostring(level)
	self.m_nameLabel:setString(name)
	local desc = skillInfo:call("getDescription")
	self.m_descLabel:setString(desc)
end

function DragonChangeSkillCell:onEnter()
	self:register()
end

function DragonChangeSkillCell:register()
	local function onRefresh( ref )
		if ref == nil then
			return;
		end

		ref = tolua.cast(ref, "CCString")
		local skillId = ref:getCString()
		if skillId == self.m_skillId then
			self.m_yesSprite:setVisible(true)
		else
			self.m_yesSprite:setVisible(false)
		end
	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "dragonSkill_cell_change")
	MyPrint("HeroSkillView:onEnter registerScriptObserver")
end

function DragonChangeSkillCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonSkill_cell_change")
end

function DragonChangeSkillCell:onTouchBegan(x, y)
	self.m_startY = y
	if self.m_clickArea ~= nil and touchInside(self.m_clickArea, x, y) and touchInside(self.m_touchNode, x, y) then
		return true
	end
end

function DragonChangeSkillCell:onTouchMoved(x, y)
end

function DragonChangeSkillCell:onTouchEnded(x, y)
	if self.m_clickArea ~= nil and touchInside(self.m_clickArea, x, y) and touchInside(self.m_touchNode, x, y) and math.abs(y - self.m_startY) < 30 then
		if self.m_yesSprite:isVisible() then
			self.m_yesSprite:setVisible(false)
			CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_deselect", CCString:create(self.m_skillId))
		else
			CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_select", CCString:create(self.m_skillId))
		end
	end
end
------------------------------------------ DragonChangeSkillCell End --------------------------------------------

------------------------------------------ DragonChangeSkillView Start --------------------------------------------

function DragonChangeSkillView:create(skillId, uuid)
	local view = DragonChangeSkillView.new()
	if view:initView(skillId, uuid) == false then
		return nil
	end
  	return view
end

function DragonChangeSkillView:initView(skillId, uuid)
	if self:init(true, 0) == false then
		MyPrint("DragonChangeSkillView init error")
    	return false
	end

	self:setHDPanelFlag(true)

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonReplaceSkill.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("DragonChangeSkillView loadccb error")
		return false
	end

	self.m_uuid = uuid
    self.m_dragon = DragonController:call("getDragonInfoByUuid", tostring(self.m_uuid))
    if self.m_dragon == nil then
    	return false
    end

	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)
  	CCCommonUtilsForLua:setButtonTitle(self.m_getMoreBtn, getLang("164950"))

    self.m_titleTxt:setString(getLang("164821"))
    self.m_skillId = skillId
    self:generateData()
	self.ccbNode = nodeccb
	self.m_btnMsgLabel:setString(getLang("164823"))
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
	self:registerScriptTouchHandler(onTouch)
    self:call("setTouchEnabled", true)

    return true
end

function DragonChangeSkillView:refreshView()
	if selectSkillId == "" then
		self.m_skillNameTxt1:setString(getLang("164861"))
		self.m_skillDescTxt1:setString("")
		self.m_skillPicNode1:removeAllChildren()
		self.m_inBtnGoldNum:setString("0")
		self.m_replaceBtn:setEnabled(false)
	else
		local selectSkillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(selectSkillId))
		if selectSkillInfo == nil then
			self.m_skillNameTxt1:setString(getLang("164861"))
			self.m_skillDescTxt1:setString("")
			self.m_skillPicNode1:removeAllChildren()
			self.m_inBtnGoldNum:setString("0")
			self.m_replaceBtn:setEnabled(false)
		else
			local pic = selectSkillInfo:call("getPic")
			local sF = CCLoadSprite:call("getSF",pic)
			if sF == nil then
				pic = "dragon_skill_1.png"
			end
			local quality = selectSkillInfo:call("getQuality")
		    local picBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
			local spr = CCLoadSprite:createSprite(pic)
			local sprBg = CCLoadSprite:createSprite(picBg)
		    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 100, true)
			self.m_skillPicNode1:removeAllChildren()
			self.m_skillPicNode1:addChild(sprBg)
			self.m_skillPicNode1:addChild(spr)

			local name = selectSkillInfo:call("getName")
			local level = selectSkillInfo:call("getLevel")
			name = name.." Lv."..tostring(level)
			self.m_skillNameTxt1:setString(name)
			local desc = selectSkillInfo:call("getDescription")
			self.m_skillDescTxt1:setString(desc)

			local itemId = selectSkillInfo:call("getItemId")
			local cost = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "learn_gold")
			self.m_inBtnGoldNum:setString(cost)
			self.m_replaceBtn:setEnabled(true)
		end
	end
end

function DragonChangeSkillView:initSkillInfo()
	local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_skillId))
	if skillInfo == nil then
		return
	end
	self.m_dragon = DragonController:call("getDragonInfoByUuid", tostring(self.m_uuid))
    if self.m_dragon == nil then
    	return
    end
	
	local pic = skillInfo:call("getPic")
	local quality = skillInfo:call("getQuality")
	local picBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
	local sF = CCLoadSprite:call("getSF",pic)
	if sF == nil then
		pic = "dragon_skill_1.png"
	end
	local spr = CCLoadSprite:createSprite(pic)
	local sprBg = CCLoadSprite:createSprite(picBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 100, true)
	self.m_skillPicNode:removeAllChildren()
	self.m_skillPicNode:addChild(sprBg)
	self.m_skillPicNode:addChild(spr)

	local name = skillInfo:call("getName")
	local level = skillInfo:call("getLevel")
	name = name.." Lv."..tostring(level)
	self.m_skillNameTxt:setString(name)
	local desc = skillInfo:call("getDescription")
	self.m_skillDescTxt:setString(desc)

	self.m_speSkillCnt = 0
	self.m_special = skillInfo:call("getSpecialFlag")
	local skillStr = self.m_dragon:call("getSkill")
	local skillTab = string.split(skillStr, "|")
	for i=1,#skillTab do
		local info = DragonController:call("getDragonSkillInfoByUuid", tostring(skillTab[i]))
		if info ~= nil then
			local special = info:call("getSpecialFlag")
			if special == 1 then
				self.m_speSkillCnt = 1
				break
			end
		end
	end

	self.m_slotQuality = 0
	local index = skillInfo:call("getIndex")
	local dragonBaseId = self.m_dragon:call("getBaseId")
    local slotQuality = CCCommonUtilsForLua:call("getPropById", dragonBaseId, "skill_slot_quality")
    local slotQualityTbl = string.split(slotQuality, "|")
    MyPrint("DragonChangeSkillView:initSkillInfo slotQuality is "..tostring(slotQuality))
    MyPrint("DragonChangeSkillView:initSkillInfo index is "..tostring(index))
    if slotQualityTbl[index + 1] ~= nil then
    	self.m_slotQuality = tonumber(slotQualityTbl[index + 1])
    	local parPath = ""
        if self.m_slotQuality == 3 then
            parPath = "DragonSkill_1"
        elseif self.m_slotQuality >= 4 then
            parPath = "DragonSkill_0"
        end

        if parPath ~= "" then
            local particle = ParticleController:call("createParticle", parPath)
            self.m_skillPicNode:addChild(particle)
            particle:setPosition(cc.p(-2, -2))
            MyPrint("DragonSkillNodeWithUp:setData add particle")
        end
    end
    MyPrint("DragonChangeSkillView:initSkillInfo self.m_slotQuality is "..tostring(self.m_slotQuality))
end

function DragonChangeSkillView:generateData()
	self:initSkillInfo()
    self:refreshView()
	-- 筛选技能
	-- state = DragonSkillState.Idle 同时 belongId 包含dragonItemId或者为all
	-- 获取数据
	local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_skillId))
	if skillInfo == nil then
		return
	end
	self.m_dragon = DragonController:call("getDragonInfoByUuid", tostring(self.m_uuid))
    if self.m_dragon == nil then
    	return
    end
	local m_curskillItemId = skillInfo:call("getItemId")
	local dragonSkill = self.m_dragon:call("getSkill")
	local dragonSkillTable = string.split(dragonSkill, "|")
	local dragonSkillItemTable = {}
	for i=1,#dragonSkillTable do
		local info = DragonController:call("getDragonSkillInfoByUuid", tostring(dragonSkillTable[i]))
		if info ~= nil then
			local itemId = info:call("getItemId")
			table.insert(dragonSkillItemTable, itemId)
		end		
	end

	self.m_data = {}
  	local data = DragonController:call("getDragonSkillVector")
  	if data == nil or type(data) ~= "table" then
  		return
  	end

  	for k,v in pairs(data) do
  		if v ~= nil then
	  		local state = v:call("getState")
	  		local belongId = v:call("getBelongId")
	  		local quality = v:call("getQuality")
	  		local skillItemId = v:call("getItemId")
	  		local find = false
	  		for i=1,#dragonSkillItemTable do
	  			if dragonSkillItemTable[i] == skillItemId then
	  				find = true
	  				break
	  			end
	  		end
	  		if find == false or skillItemId == m_curskillItemId then
		  		if DragonSkillState.Idle == tonumber(state) then
		  			if belongId == "all" then
		  				table.insert(self.m_data, {skillId = k, quality = quality})
		  			else
		  				local dragonItemId = self.m_dragon:call("getBaseId")
		  				if dragonItemId ~= "" and string.find(belongId, dragonItemId) ~= nil then
		  					table.insert(self.m_data, {skillId = k, quality = quality})
		  				end
			  		end
		  		end
		  	end
	  	end
  	end
  	function sort(a,b)
    	return a.quality > b.quality
  	end
  	table.sort(self.m_data, sort)

  	self.m_tipNode:setVisible(false)
  	if #self.m_data == 0 then
  		self.m_tipNode:setVisible(true)
  		self.m_tipLabel:setString(getLang("165022"))
  	end

  	if self._tableviewList then
        self._tableviewList:resetListByNumChange(#self.m_data)
        local offset = self._tableviewList:getContentOffset()
        offset.y = math.max(self._tableviewList:minContainerOffset().y, math.min(self._tableviewList:maxContainerOffset().y, offset.y))
        self._tableviewList:reloadData()
        self._tableviewList:setContentOffset(offset);
    else
        local listViewSize = self.m_infoList:getContentSize()
        local cellSize = DragonChangeSkillCellSize

        local function createFunc(index)
            local item = DragonChangeSkillCell.new()
            return item:create({
                skillId = self.m_data[index + 1].skillId,
                clickArea = self.m_infoList
            })
        end

        local function refreshFunc(cell, index)
            cell:setData({
                skillId = self.m_data[index + 1].skillId
                })
        end

        self._tableviewList = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellNum     = #self.m_data,
            cellSize    = cellSize,
        })

        self.m_infoList:addChild(self._tableviewList)
        self.listViewSize = listViewSize
    end
end

function DragonChangeSkillView:onClickGetMore()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	PopupViewController:addPopupView(ItemGetMethodView:create(211132))
end

function DragonChangeSkillView:onClickReplace()
	MyPrint("DragonChangeSkillView:onClickReplace")
	self.m_dragon = DragonController:call("getDragonInfoByUuid", tostring(self.m_uuid))
    if self.m_dragon == nil then
    	return
    end
	DragonController:call("replaceDragonSkill", tostring(self.m_skillId), tostring(selectSkillId), tostring(self.m_uuid))
	self = tolua.cast(self, "PopupBaseView")
	self:call("closeSelf")	
end

function DragonChangeSkillView:onEnter()
	self:register()
end

function DragonChangeSkillView:register()
	local function onHandleCanSelect( ref )
		if ref == nil then
			return;
		end

		ref = tolua.cast(ref, "CCString")
		local skillId = ref:getCString()
		local info = DragonController:call("getDragonSkillInfoByUuid", tostring(skillId))
		if info == nil then
			return
		end

		local skillQuality = info:call("getQuality")
		if skillQuality > self.m_slotQuality then
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("165255"))
			return
		end

		local special = info:call("getSpecialFlag")
		-- 判断特殊技能是否达到数量上限
		if self.m_speSkillCnt > 0 and special == 1 and self.m_special ~= 1 then
			LuaController:flyHint("", "", getLang("164830"))
		else
			selectSkillId = skillId
			CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_change", CCString:create(skillId))
			self:refreshView()
		end
	end
	local function onHandleDeselect( ref )
		if ref == nil then
			return
		end

		ref = tolua.cast(ref, "CCString")
		local skillId = ref:getCString()
		if selectSkillId == skillId then
			selectSkillId = ""
		end
		self:refreshView()
	end
	local function onHandleRefresh( ref )
		self:generateData()
	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onHandleCanSelect)
	local handler1 = t:registerHandler(onHandleRefresh)
	local handler2 = t:registerHandler(onHandleDeselect)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "dragonSkill_cell_select")
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "dragonSkill_refresh_view")
	CCSafeNotificationCenter:registerScriptObserver(self, handler2, "dragonSkill_cell_deselect")
	MyPrint("HeroSkillView:onEnter registerScriptObserver")
end

function DragonChangeSkillView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonSkill_cell_select")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonSkill_cell_deselect")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonSkill_refresh_view")
end

function DragonChangeSkillView:onTouchBegan(x, y)
	return true
end

function DragonChangeSkillView:onTouchMoved(x, y)
end

function DragonChangeSkillView:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		MyPrint("DragonChangeSkillView:onTouchEnded touchInside m_touchNode")
		self = tolua.cast(self, "PopupBaseView")
		self:call("closeSelf")
	end
end

return DragonChangeSkillView







