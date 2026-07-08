DragonUpgradeSkillView = class("DragonUpgradeSkillView", function()
        return PopupBaseView:create()
    end
)
DragonUpgradeSkillView.__index = DragonUpgradeSkillView

local DragonSkillState = {
	Idle = 1, -- 空闲
	Using = 2, -- 装备中	
}

local DragonUpgradeSkill_Cell_Height = 85
local DragonUpgradeSkill_Cell_Width = 520
local DragonUpgradeSkillCellSize = CCSize(520, 85)
local selectSkillId = {}
------------------------------------------ DragonUpgradeSkillCell Start --------------------------------------------
local DragonUpgradeSkillCell = class("DragonUpgradeSkillCell", function()
    return cc.Layer:create()
end)

function DragonUpgradeSkillCell:create(param)
    local ret = DragonUpgradeSkillCell.new()
    if ret:init(param) == false then
    	return nil
    end
    return ret
end

function DragonUpgradeSkillCell:init(param)
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonUpgradeSkillCell.ccbi"
	local  proxy = cc.CCBProxy:create()
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("DragonUpgradeSkillCell loadccb error")
		return false
	end
	self:setContentSize(CCSizeMake(DragonUpgradeSkill_Cell_Width, DragonUpgradeSkill_Cell_Height))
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

function DragonUpgradeSkillCell:setData(param)
	MyPrint("DragonUpgradeSkillCell:setData")
	self.m_skillId = param.skillId
	local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_skillId))
	if skillInfo == nil then
		return
	end
	self.m_yesSprite:setVisible(false)
	for i=1,#selectSkillId do
		if self.m_skillId == selectSkillId[i] then
			self.m_yesSprite:setVisible(true)
			break
		end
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

function DragonUpgradeSkillCell:onEnter()
	self:register()
end

function DragonUpgradeSkillCell:register()
	local function onRefresh( ref )
		if ref == nil then
			return;
		end

		ref = tolua.cast(ref, "CCString")
		local skillId = ref:getCString()
		if skillId == self.m_skillId then
			self.m_yesSprite:setVisible(true)
		end
	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "dragonSkill_cell_change")
	MyPrint("DragonUpgradeSkillCell:onEnter registerScriptObserver")
end

function DragonUpgradeSkillCell:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonSkill_cell_change")
end

function DragonUpgradeSkillCell:onTouchBegan(x, y)
	self.m_startY = y
	if self.m_clickArea ~= nil and touchInside(self.m_clickArea, x, y) and touchInside(self.m_touchNode, x, y) then
		return true
	end
end

function DragonUpgradeSkillCell:onTouchMoved(x, y)
end

function DragonUpgradeSkillCell:onTouchEnded(x, y)
	if self.m_clickArea ~= nil and touchInside(self.m_clickArea, x, y) and touchInside(self.m_touchNode, x, y) and math.abs(y - self.m_startY) < 30 then
		if self.m_yesSprite:isVisible() then
			self.m_yesSprite:setVisible(false)
			CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_deselect", CCString:create(self.m_skillId))
		else
			CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_select", CCString:create(self.m_skillId))
		end
	end
end
------------------------------------------ DragonUpgradeSkillCell End --------------------------------------------

------------------------------------------ DragonUpgradeSkillView Start --------------------------------------------

function DragonUpgradeSkillView:create(skillId, dragonUuid)
	local view = DragonUpgradeSkillView.new()
	if view:initView(skillId, dragonUuid) == false then
		return nil
	end
  	return view
end

function DragonUpgradeSkillView:initView(skillId, dragonUuid)
	if self:init(true, 0) == false then
		MyPrint("DragonUpgradeSkillView init error")
    	return false
	end

	self:setHDPanelFlag(true)

	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonUpgradeSkill.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("DragonUpgradeSkillView loadccb error")
		return false
	end

	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)

    self.m_titleTxt:setString(getLang("164822"))
    CCCommonUtilsForLua:setButtonTitle(self.m_upgradeBtn, getLang("164824"))
    CCCommonUtilsForLua:setButtonTitle(self.m_getMoreBtn, getLang("164950"))
    
    self.m_skillId = skillId
    self.m_dragonUuid = dragonUuid
    MyPrint("DragonUpgradeSkill:init self.m_dragonUuid is "..tostring(self.m_dragonUuid))
    self.m_curExp = 0
    self.m_totalExp = 0
    self.m_overExp = false
    local dataConfig = DragonController:call("getDragonDataConfig")
    self.expEatPro = 1.0
    if #dataConfig >= 13 then
    	self.expEatPro = tonumber(dataConfig[13])
    end
    MyPrint("DragonUpgradeSkill self.expEatPro is "..tostring(self.expEatPro))
    self:generateData()
	self.ccbNode = nodeccb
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

function DragonUpgradeSkillView:refreshView()
  	local str = tostring(self.m_curExp)
	str = str.."/"..tostring(self.m_totalExp)
	self.m_progressTxt:setString(str)
	local pro = 0
	if totalExp ~= 0 then
		pro = tonumber(self.m_curExp / self.m_totalExp)
	end
	pro = math.max(0, pro)
	pro = math.min(1, pro)
	self.m_progress:setScaleX(pro)

	if selectSkillId ~= nil and #selectSkillId > 0 then
		self.m_upgradeBtn:setEnabled(true)
	else
		self.m_upgradeBtn:setEnabled(false)
	end

	self.m_tipsTxt:setString("")
	if self.m_curExp >= self.m_totalExp then
		local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_skillId))
		if skillInfo == nil then
			return
		end
		local totalExp = 0
		local quality = skillInfo:call("getQuality")
		local level = skillInfo:call("getLevel")
		local desLevel = level
		local skillExpTable = CCCommonUtilsForLua:getGroupByKey("dragon_skill_exp")
		for key,value in pairs(skillExpTable) do
			if tonumber(value.quality) == quality and tonumber(value.level) == desLevel then
				totalExp = totalExp + tonumber(value.exp)
				if totalExp > self.m_totalExp then
					break
				end
				desLevel = desLevel + 1
			end
	  	end

	  	MyPrint("DragonUpgradeSkillView:refreshView totalExp is ",totalExp)
	  	MyPrint("DragonUpgradeSkillView:refreshView desLevel is ",desLevel)
	  	self.m_tipsTxt:setString(getLang("165041", tostring(desLevel)))
	end
end

function DragonUpgradeSkillView:initSkillInfo()
	local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_skillId))
	if skillInfo == nil then
		return
	end

	local dragonInfo = DragonController:call("getDragonInfoByUuid", tostring(self.m_dragonUuid))
	if dragonInfo == nil then
		return
	end

	local pic = skillInfo:call("getPic")
	local sF = CCLoadSprite:call("getSF",pic)
	if sF == nil then
		pic = "dragon_skill_1.png"
	end
	local quality = skillInfo:call("getQuality")
	local picBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
	local level = skillInfo:call("getLevel")
	local spr = CCLoadSprite:createSprite(pic)
	local sprBg = CCLoadSprite:createSprite(picBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 100, true)
	self.m_skillPicNode:removeAllChildren()
	self.m_skillPicNode:addChild(sprBg)
	self.m_skillPicNode:addChild(spr)

	local index = skillInfo:call("getIndex")
	local dragonBaseId = dragonInfo:call("getBaseId")
    local slotQuality = CCCommonUtilsForLua:call("getPropById", dragonBaseId, "skill_slot_quality")
    local slotQualityTbl = string.split(slotQuality, "|")
    MyPrint("DragonSkillNodeWithUp:setData slotQuality is "..tostring(slotQuality))
    MyPrint("DragonSkillNodeWithUp:setData index is "..tostring(index))
    if slotQualityTbl[index + 1] ~= nil then
        local slotQ = tonumber(slotQualityTbl[index + 1])
        MyPrint("DragonSkillNodeWithUp:setData slotQ is "..tostring(slotQ))
        local parPath = ""
        if slotQ == 3 then
            parPath = "DragonSkill_1"
        elseif slotQ >= 4 then
            parPath = "DragonSkill_0"
        end

        if parPath ~= "" then
            local particle = ParticleController:call("createParticle", parPath)
            self.m_skillPicNode:addChild(particle)
            particle:setPosition(cc.p(-2, -2))
            MyPrint("DragonSkillNodeWithUp:setData add particle")
        end
    end

	local name = skillInfo:call("getName")
	name = name.." Lv."..tostring(level)
	self.m_skillNameTxt:setString(name)
	local desc = skillInfo:call("getDescription")

	local itemId = skillInfo:call("getItemId")
	local descDialog = CCCommonUtilsForLua:call("getPropById", itemId, "desc")
    local descNum = CCCommonUtilsForLua:call("getPropById", itemId, "desc_num")
    local addNum = CCCommonUtilsForLua:call("getPropById", itemId, "base_add")
    local descTbl = string.split(descNum, "|")
    local addTbl = string.split(addNum, "|")
    local maxLv = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "maxlv"))
    local initLv = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "init_lv"))

    --下一等级：{0}
    local tempTbl = {}
    if #descTbl == #addTbl and #descTbl > 0 then
    	for i=1,#descTbl do
          	tempTbl[i] = tostring(tonumber(descTbl[i]) + (tonumber(level + 1) - initLv) * tonumber(addTbl[i]))
        end
    elseif #descTbl > 0 and #addTbl > 0 then
        for i=1,#descTbl do
	        tempTbl[i] = tostring(tonumber(descTbl[i]) + (tonumber(level + 1) - initLv) * tonumber(addTbl[1]))
    	end
    end
    descDialog = getLangWithTable(descDialog, tempTbl)
    descDialog = getLang("164450", descDialog)
    desc = desc..("\n")..descDialog

    --满级:{0}
    tempTbl = {}
    if #descTbl == #addTbl and #descTbl > 0 then
    	for i=1,#descTbl do
          	tempTbl[i] = tostring(tonumber(descTbl[i]) + (maxLv - initLv) * tonumber(addTbl[i]))
        end
    elseif #descTbl > 0 and #addTbl > 0 then
        for i=1,#descTbl do
	        tempTbl[i] = tostring(tonumber(descTbl[i]) + (maxLv - initLv) * tonumber(addTbl[1]))
    	end
    end
    descDialog = CCCommonUtilsForLua:call("getPropById", itemId, "desc")
    descDialog = getLangWithTable(descDialog, tempTbl)
    descDialog = getLang("167020", descDialog)
    desc = desc..("\n")..descDialog

	self.m_skillDescTxt:setString(desc)

	local curExp = skillInfo:call("getExp")
	self.m_curExp = tonumber(curExp)
	local level = skillInfo:call("getLevel")
	local quality = skillInfo:call("getQuality")
	local totalExp = 1
	local skillExpTable = CCCommonUtilsForLua:getGroupByKey("dragon_skill_exp")
	for key,value in pairs(skillExpTable) do
		if tonumber(value.quality) == quality and tonumber(value.level) == level then
			totalExp = tonumber(value.exp)
			break
		end
  	end
  	self.m_totalExp = totalExp
end

function DragonUpgradeSkillView:generateData()
	self:initSkillInfo()
	self:refreshView()
	-- 筛选技能
	-- state = DragonSkillState.Idle
	-- 获取数据
  	self.m_data = {}
  	local data = DragonController:call("getDragonSkillVector")
  	if data == nil or type(data) ~= "table" then
  		return
  	end

  	for k,v in pairs(data) do
  		if v ~= nil then
	  		local state = v:call("getState")
	  		local quality = v:call("getQuality")
	  		local skillId = v:call("getUuid")
	  		local itemId = v:call("getItemId")
	  		local born = CCCommonUtilsForLua:call("getPropById", itemId, "born_dragon")
	  		if skillId ~= self.m_skillId and DragonSkillState.Idle == tonumber(state) and born == "" then
	  			table.insert(self.m_data, {skillId = k, quality = quality})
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
  		self.m_tipLabel:setString(getLang("165023"))
  	end

	if self._tableviewList then
        self._tableviewList:resetListByNumChange(#self.m_data)
        local offset = self._tableviewList:getContentOffset()
        offset.y = math.max(self._tableviewList:minContainerOffset().y, math.min(self._tableviewList:maxContainerOffset().y, offset.y))
        self._tableviewList:reloadData()
        self._tableviewList:setContentOffset(offset);
    else
        local listViewSize = self.m_infoList:getContentSize()
        local cellSize = DragonUpgradeSkillCellSize

        local function createFunc(index)
            local item = DragonUpgradeSkillCell.new()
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

function DragonUpgradeSkillView:onClickUpgrade()
	MyPrint("DragonUpgradeSkillView:onClickUpgrade")
	for i=1,#selectSkillId do
		local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(selectSkillId[i]))
		if skillInfo ~= nil then
			local quality = skillInfo:call("getQuality")
			if quality >= 3 then
				local function confirmFunc()
					self:secondConfirm()
				end
				YesNoDialog:show(getLang("164863"), confirmFunc)
				return
			end
		end
	end

	self:secondConfirm()
end

function DragonUpgradeSkillView:onClickGetMore()
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	PopupViewController:addPopupView(ItemGetMethodView:create(211132))
end

function DragonUpgradeSkillView:secondConfirm()
	DragonController:call("upgradeDragonSkill", tostring(self.m_skillId), selectSkillId)
	self = tolua.cast(self, "PopupBaseView")
	self:call("closeSelf")
end

function DragonUpgradeSkillView:onEnter()
	self:register()
end

function DragonUpgradeSkillView:register()
	local function onHandleCanSelect( ref )
		if ref == nil then
			return
		end

		ref = tolua.cast(ref, "CCString")
		local skillId = ref:getCString()
		local addSkillInfo = DragonController:call("getDragonSkillInfoByUuid", skillId)
		if addSkillInfo == nil then
			return
		end

		local addExp = addSkillInfo:call("getTotalExp") * self.expEatPro
		if self.m_curExp + addExp >= self.m_totalExp then
			if self.m_overExp == false then
				self.m_overExp = true
			else
				LuaController:flyHint("", "", getLang("164835"))
				return
			end
		end
		self.m_curExp = self.m_curExp + addExp
		table.insert(selectSkillId, skillId)
		self:refreshView()
		CCSafeNotificationCenter:call("postNotification", "dragonSkill_cell_change", CCString:create(skillId))
	end
	local function onHandleDeselect( ref )
		if ref == nil then
			return
		end

		ref = tolua.cast(ref, "CCString")
		local skillId = ref:getCString()
		local addSkillInfo = DragonController:call("getDragonSkillInfoByUuid", skillId)
		if addSkillInfo == nil then
			return
		end

		local addExp = addSkillInfo:call("getTotalExp") * self.expEatPro
		for i=1,#selectSkillId do
			if skillId == selectSkillId[i] then
				table.remove(selectSkillId, i)
				self.m_curExp = self.m_curExp - addExp
				if self.m_curExp < self.m_totalExp then
					self.m_overExp = false
				end
				self.m_curExp = math.max(0, self.m_curExp)
				break;
			end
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
	MyPrint("DragonUpgradeSkillView:onEnter registerScriptObserver")
end

function DragonUpgradeSkillView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonSkill_cell_select")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonSkill_cell_deselect")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonSkill_refresh_view")
end

function DragonUpgradeSkillView:onTouchBegan(x, y)
	return true
end

function DragonUpgradeSkillView:onTouchMoved(x, y)
end

function DragonUpgradeSkillView:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		MyPrint("DragonUpgradeSkillView:onTouchEnded touchInside m_touchNode")
		self = tolua.cast(self, "PopupBaseView")
		self:call("closeSelf")
	end
end

return DragonUpgradeSkillView







