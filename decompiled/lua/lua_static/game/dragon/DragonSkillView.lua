DragonSkillView = class("DragonSkillView", function()
        return PopupBaseView:create()
    end
)
DragonSkillView.__index = DragonSkillView

local DragonSkill_Cell_Height = 113
local DragonSkill_Cell_Width = 640
local DragonSkillCellSize = CCSize(640, 113)
local DragonSkillCellHDSize = CCSize(1536, 271)
local skillTable = DragonController:call("getDragonSkillVector")

------------------------------------------ DragonSkillCell Start --------------------------------------------
local DragonSkillCell = class("DragonSkillCell", function()
    return cc.Layer:create()
end)

function DragonSkillCell:create(param)
    local ret = DragonSkillCell.new()
    if ret:init(param) == false then
    	return nil
    end
    return ret
end

function DragonSkillCell:init(param)
	--初始化界面
	MyPrint("DragonSkillCell init start")
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/DragonSkillCell.ccbi"
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
  	self.m_bIsPad = m_bIsPad
  	if self.m_bIsPad then
  		ccbiURL = "hdccbi/DragonSkillCell.ccbi"
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("DragonSkillCell loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
	self:addChild(nodeccb)

	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)

	MyPrint("DragonSkillCell m_skillId is "..param.skillId)
	self.m_skillId = param.skillId
    self.m_dragonUuid = param.dragonUuid
    self.m_clickArea = param.clickArea
	self:setData(param)

	return true
end

function DragonSkillCell:setData(param)
    self.m_skillId = param.skillId
    MyPrint("DragonSkillCell setData start")
    self.obtain = false
    if skillTable[tostring(self.m_skillId)] ~= nil then
        self.obtain = true
    end

    local pic = ""
    local quality = 0
    local name = ""
    local desc = ""
    local level = 1
    local ownerId = ""

    if self.obtain == true then
        local skillInfo = skillTable[tostring(self.m_skillId)]
        pic = skillInfo:call("getPic")
        quality = skillInfo:call("getQuality")
        name = skillInfo:call("getName")
        desc = skillInfo:call("getDescription")
        level = skillInfo:call("getLevel")
        self.level = level
        self.maxLevel = skillInfo:call("getMaxLv")
        ownerId = skillInfo:call("getOwnerId")
    else
        pic = CCCommonUtilsForLua:call("getIcon", tostring(self.m_skillId))
        quality = tonumber(CCCommonUtilsForLua:call("getPropById", tostring(self.m_skillId), "quality"))
        name = CCCommonUtilsForLua:call("getNameById", tostring(self.m_skillId))
        desc = CCCommonUtilsForLua:call("getPropById", tostring(self.m_skillId), "desc")
        local descNum = CCCommonUtilsForLua:call("getPropById", tostring(self.m_skillId), "desc_num")
        local descTab = string.split(descNum, "|")
        MyPrint("DragonSkillCell descNum is "..descNum)
        desc = getLangWithTable(desc, descTab)
    end

    local sf = CCLoadSprite:call("getSF",pic)
    if sf == nil then
        MyPrint("DragonSkillCell:getSF is nil")
        pic = "dragon_skill_1.png"
    end
    local sprBg = CCLoadSprite:createSprite(CCCommonUtilsForLua:call("getToolBgByColor", tonumber(quality))) --
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 80, true)
    local spr = CCLoadSprite:createSprite(pic)
    self.m_picNode:removeAllChildren()
    self.m_picNode:addChild(sprBg)
    self.m_picNode:addChild(spr)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 75, true)
    CCCommonUtilsForLua:call("setSpriteGray", spr, not(self.obtain))
    name = name.." Lv."..tostring(level)
    self.m_nameLabel:setString(name)
    self.m_desLabel:setString(desc)

    self.m_ownNode:setVisible(false)
    if ownerId ~= "" then
        self.m_ownNode:setVisible(true)
        self.m_dragonHeadNode:removeAllChildren()
        local pic = CCCommonUtilsForLua:call("getPropById", tostring(ownerId), "head_icon")
        pic = pic..".png"
        if CCLoadSprite:call("getSF", pic) == nil then
            pic = "dragon_head1.png"
        end
        local spr = CCLoadSprite:createSprite(pic)
        self.m_dragonHeadNode:addChild(spr)
    end
end

function DragonSkillCell:onTouchBegan(x, y)
    self.m_startY = y
    if touchInside(self.m_touchNode, x, y) and touchInside(self.m_clickArea, x, y) then
        return true
    end
    return false
end

function DragonSkillCell:onTouchMoved(x, y)
end

function DragonSkillCell:onTouchEnded(x, y)
    if touchInside(self.m_touchNode, x, y) and math.abs(y - self.m_startY) < 30 then
        if CCCommonUtilsForLua:call("isFunOpenByKey", "dragon_skill_levelup") == false then
            LuaController:flyHint("", "", getLang("164560"))
            return
        end

        if self.obtain then
            if tonumber(self.level) >= tonumber(self.maxLevel) then
                LuaController:flyHint("", "", getLang("164827"))
                return
            end

            local skillInfo = skillTable[tostring(self.m_skillId)]
            local dragonInfo = DragonController:call("getDragonInfoByUuid", tostring(self.m_dragonUuid))
            if skillInfo ~= nil and dragonInfo ~= nil then
                local index = skillInfo:call("getIndex")
                if index ~= -1 then
                    local dragonLevel = dragonInfo:call("getLevel")
                    local unLockLevel = dragonInfo:call("getSkillUnlockLevel", index)
                    if dragonLevel < unLockLevel then
                        LuaController:flyHint("", "", getLang("164832"))
                        return
                    end
                end
            end

            local path = "game.dragon.DragonUpgradeSkillView"
            package.loaded[path] = nil
            require(path)
            PopupViewController:addPopupView(DragonUpgradeSkillView:create(self.m_skillId, tostring(self.m_dragonUuid)))
        else
            local belongId = CCCommonUtilsForLua:call("getPropById", self.m_skillId, "born_dragon")
            if belongId ~= "" then
                local dragonEggId = CCCommonUtilsForLua:call("getPropById", belongId, "egg_id")
                local params = {}
                params.baseId = belongId
                params.itemId = ""
                params.fromShare = "0"
                params.power = "0"
                params.owner = ""
                params.name = ""
                params.skill = ""
                params.skillLv = ""
                local path = "game.dragon.DragonPreviewView"
                package.loaded[path] = nil
                require(path)
                PopupViewController:call("addPopupInView", DragonPreviewView:create(params))
            else
                local itemId = CCCommonUtilsForLua:call("getPropById", self.m_skillId, "get_staff")
                local itemInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
                if itemInfo then
                    local toolNum = itemInfo:call("getCNT")
                    if toolNum > 0 then
                        PopupViewController:call("removeAllPopupView")
                        DragonManager.openDragonBag()
                        return
                    end
                end
                local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
                PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId))
            end
        end
    end
end

------------------------------------------ DragonSkillCell End --------------------------------------------

------------------------------------------ DragonSkillView Start --------------------------------------------

function DragonSkillView:create(params)
	local view = DragonSkillView.new()
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function DragonSkillView:initView(params)
	if self:init(true, 1) == false then
		MyPrint("DragonSkillView init error")
    	return false
	end

	self:setHDPanelFlag(true)
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
    self.m_baseScale = 1.0
	ccbiURL = "ccbi/DragonSkillView.ccbi"
  	self.m_bIsPad = m_bIsPad
  	if self.m_bIsPad then
  		ccbiURL = "hdccbi/DragonSkillView.ccbi"
        self.m_baseScale = 2.4
  	end
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		MyPrint("DragonSkillView loadccb error")
		return false
	end

	self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)

	local addHeight = self:call("getExtendHeight")
    self.m_infoList:setPositionY(self.m_infoList:getPositionY() - addHeight)
    self.m_infoList:setContentSize(CCSize(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height + addHeight))
    self.m_bg:setContentSize(CCSize(self.m_bg:getContentSize().width, self.m_bg:getContentSize().height + addHeight))

    self.m_titleTxt:setString(getLang("164820"))
    self.m_tipTxt:setString(getLang("164853"))
    self.m_uuid = params.uuid

    self:refreshView()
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

function DragonSkillView:initDragonSkill()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", tostring(self.m_uuid))
    if dragonInfo == nil then
        return
    end

    self.m_nameTxt:setString(getLang("164852", getLang(dragonInfo:call("getName"))))
    local skill = dragonInfo:call("getSkill")
    local skillIdTab = string.split(skill, "|")
    if type(skillIdTab) ~= "table" or #skillIdTab == 0 then
        return
    end

    local sortTbl = {}
    for i=1,#skillIdTab do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillIdTab[i])
        if skillInfo ~= nil then
            local index = skillInfo:call("getIndex")
            sortTbl[#sortTbl + 1] = { skillId = skillIdTab[i], unLockLevel = dragonInfo:call("getSkillUnlockLevel", index)}
        end
    end
    local function comp(a,b)
        return a.unLockLevel < b.unLockLevel
    end

    table.sort( sortTbl, comp )
    if self.scrollView == nil then
        self.scrollView = cc.ScrollView:create()
        self.scrollView:setViewSize(self.m_skillInfoList:getContentSize())
        self.scrollView:setPosition(cc.p(0,0))
        self.scrollView:setScale(1.0)
        self.scrollView:ignoreAnchorPointForPosition(true)
        self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_skillInfoList:addChild(self.scrollView);
    end

    self.scrollView:getContainer():removeAllChildren()
    local width = 0
    local i = 0
    for i=1,#sortTbl do
        local node = createDragonSkillNodeWithUp({
                skillUuid = sortTbl[i].skillId,
                dragonUuid = self.m_uuid
            })
        local contain = cc.Node:create()
        contain:setContentSize(CCSize(120, 180))
        contain:addChild(node)
        node:setPosition(cc.p(0, 0))
        contain:setPosition(cc.p(width, 0))
        width = width + contain:getContentSize().width

        self.scrollView:addChild(contain)
    end

    self.scrollView:setContentSize(CCSize(width,self.m_skillInfoList:getContentSize().height))
    self.scrollView:setContentOffset(CCPoint(0, 0))
    self.scrollView:setTouchEnabled(false)
    self.m_moreNode:setVisible(false)
    if #skillIdTab > 4 then
        self.scrollView:setTouchEnabled(true)
        self.m_moreNode:setVisible(true)
    end
end

function DragonSkillView:sortData()
    self.m_data = {}
	local skillVec = DragonController:call("getDragonSkillVector")
    local skillObtain = {}
    if skillVec ~= nil then
        for k,v in pairs(skillVec) do
            local index = v:call("getIndex")
            if index ~= -1 then
                index = 0
            end
            local itemId = v:call("getItemId")
            skillObtain[itemId] = {}
            self.m_data[#self.m_data + 1] = {skillId = k, quality = v:call("getQuality"), obtain = 1, level = v:call("getLevel"), index = index}
        end
    end

    local skillTotalVec = CCCommonUtilsForLua:getGroupByKey("dragon_skill")
    if skillTotalVec ~= nil then
        for k,v in pairs(skillTotalVec) do
            local isOn = CCCommonUtilsForLua:call("isPropOnById", tostring(k))
            if isOn and skillObtain[k] == nil then
                local quality = 0
                if v.quality ~= nil then
                    quality = tonumber(v.quality)
                end
                self.m_data[#self.m_data + 1] = {skillId = k, quality = quality, obtain = 0, level = 1, index = -1}
            end
        end
    end

    --是否获得 闲置中>装备中 品质 等级
    function sort(a,b)
        if a.obtain == b.obtain then
            if a.index == b.index then
                if a.quality == b.quality then
                    return a.level > b.level
                else
                    return a.quality > b.quality
            end
            else
                return a.index < b.index
            end
        else
            return a.obtain > b.obtain
        end
    end

    table.sort(self.m_data, sort)
end

function DragonSkillView:refreshView()
    self:initDragonSkill()
    self:sortData()

    if self._tableviewList then
        self._tableviewList:resetListByNumChange(#self.m_data)
        local offset = self._tableviewList:getContentOffset()
        offset.y = math.max(self._tableviewList:minContainerOffset().y, math.min(self._tableviewList:maxContainerOffset().y, offset.y))
        self._tableviewList:reloadData()
        self._tableviewList:setContentOffset(offset);
    else
        local listViewSize = self.m_infoList:getContentSize()
        local cellSize = DragonSkillCellSize
        if self.m_bIsPad then
            cellSize = DragonSkillCellHDSize
        end

        local function createFunc(index)
            local item = DragonSkillCell.new()
            return item:create({
                skillId = self.m_data[index + 1].skillId,
                dragonUuid = self.m_uuid,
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

function DragonSkillView:onEnter()
    if self._tableviewList then
        self._tableviewList:setTouchEnabled(false)
        self._tableviewList:setTouchEnabled(true)
    end
	MyPrint("DragonSkillView:onEnter")
	local function onRefresh( ref )
		self:refreshView()
	end
	local t = tolua.cast(self, "cc.Node")
	local handler = t:registerHandler(onRefresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "dragonSkill_refresh_view")
	MyPrint("DragonSkillView:onEnter registerScriptObserver")
end

function DragonSkillView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "dragonSkill_refresh_view")
end

function DragonSkillView:onTouchBegan(x, y)
end

function DragonSkillView:onTouchMoved(x, y)
end

function DragonSkillView:onTouchEnded(x, y)
end

function DragonSkillView:onTipBtnClick()
	LuaController:call("showFAQ","45249")
end



return DragonSkillView







