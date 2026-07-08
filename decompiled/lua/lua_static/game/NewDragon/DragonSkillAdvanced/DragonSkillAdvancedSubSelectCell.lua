-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能进阶选择页面CELL
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
local DragonSkillAdvancedSubSelectCell = class("DragonSkillAdvancedSubSelectCell", cc.TableViewCell)
local MAX_STAR = 6
function DragonSkillAdvancedSubSelectCell:ctor(selectEvent)
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillAdvancedSubSelectCell.ccbi",0,viewSize,true,
    {'onClickBtnLock'})
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
    self.selectEvent = selectEvent
end

function DragonSkillAdvancedSubSelectCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
    end
    return self.m_mgrIns
end

function DragonSkillAdvancedSubSelectCell:refreshCell( info, idx, selectCb)
	self.m_info = info
	self.m_idx = idx
    self.selectCb = selectCb

    self:onSelect()
    self:setData(info.skillData)
end

function DragonSkillAdvancedSubSelectCell:setData(param)
	self.m_skillId = param.skillId
	local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_skillId))
	if skillInfo == nil then
		return
	end
    local itemData = {
        type = 2,
        itemId = param.itemId,
    }
    local iconNode = cc.Node:create()
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, 80,nil,nil,false,true)
    if iconNode then
        iconNode:removeChildByTag(GOODS_BG_TAG)
        DragonSkillUtils.setCircleColorBg(iconNode, param.quality, 80)
        self.ui.m_picNode:addChild(iconNode)
    end

	local name = skillInfo:call("getName")
	local skillLevel = atoi(skillInfo:call("getLevel"))
    local maxLevel = atoi(skillInfo:call("getMaxLv"))
    local strenLevel = atoi(skillInfo:call("getStrenLevel"))
	local levelStr = "Lv."..tostring(skillLevel)
    local ownerId = skillInfo:call("getOwnerId")
	self.ui.m_levelLabel:setString(levelStr)
	self.ui.m_nameLabel:setString(name)

    local itemId = param.itemId
    local descDialog = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "desc")
    local descNum = DragonSkillUtils.getCurShowValue(param.skillId)
    local text = '<s 18><c ECDCAAFF>' .. getLang(descDialog, '<s 18><c 84e9aaff>' .. tostring(descNum) .. '<s 16><c ECDCAAFF>')
    local contentLabel = IFHyperlinkText:call("create",text,cc.size(250,0), false, false)
    contentLabel:setAnchorPoint(ccp(0,0.5))
    contentLabel:setPosition(ccp(135, -68))
    self.ui.m_rootNode:addChild(contentLabel)

    local boost_level = luaXmlController:getPropByIdGroup("dragon_skill", param.itemId, "boost_level")
    self.ui.m_sprNode:removeAllChildren()
    self.ui.m_strengthLabel:setString("")
    self.ui.m_strenStarBG:setVisible(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, getLang('683835'))
    self.m_canStrength = false
    if boost_level ~= "" and skillLevel >= maxLevel then 
        local maxStrenLv = tonumber(boost_level)
        local advanced_level = tonumber(luaXmlController:getPropByIdGroup("dragon_skill", param.itemId, "advanced_level"))
        local maxStarNodeNum = DragonSkillUtils.getAdvancedLevelUIStar(advanced_level) or maxStrenLv
        for i = 1, MAX_STAR do
            local starBg = self.ui['m_starBg'..i]
            starBg:setVisible(i <= maxStarNodeNum)
        end
        self.ui.m_strenStarBG:setVisible(true) 
        self.m_canStrength = true
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, getLang('2000376'))
        if strenLevel > 0 then           
            self.ui.m_strengthLabel:setString(_lang_1("139247", string.format(" Lv.%d", strenLevel)))    --139247=强化 +{0}
            self.ui.m_sprNode:setPositionX(self.ui.m_strengthLabel:getContentSize().width + 180)
            self.ui.m_strenStarBG:setPositionX(self.ui.m_sprNode:getPositionX())
            DragonSkillUtils.setProgressTimer(strenLevel,maxStrenLv,maxStarNodeNum,self.ui.m_sprNode)
        elseif skillLevel >= maxLevel then
            self.ui.m_strengthLabel:setString(getLang("5200105", ""))
            self.ui.m_sprNode:removeAllChildren()
        end
    end

    --显示技能锁
    self.isLock = skillInfo:call("getLock")
    local suoPicName = self.isLock == 1 and "ICON_suo01.png" or "ICON_suo02.png"
    local suoSpr = CCLoadSprite:call("createSprite",suoPicName)
    CCCommonUtilsForLua:call("setSpriteMaxSize", suoSpr, 65, true)
    self.ui.m_lockBase:addChild(suoSpr)
end

function DragonSkillAdvancedSubSelectCell:onSelect( )
    if self.selectCb(self.m_idx) then
        self.ui.m_selectedIcon:setVisible( true )
    else
        self.ui.m_selectedIcon:setVisible( false )
    end
end

function DragonSkillAdvancedSubSelectCell:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function DragonSkillAdvancedSubSelectCell:onTouchMoved(x, y)
end

function DragonSkillAdvancedSubSelectCell:onTouchEnded( x,y )
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 then 
    	return 
    end
    if self.isLock == 1 then
        LuaController:flyHint("", "", getLang("52512333"))
        return
    end
    local tbl = { ["index"] = self.m_idx, }
    self.selectEvent:emit(tbl)
end

function DragonSkillAdvancedSubSelectCell:onClickBtnLock()
    local lock = 0 --0:加锁；1:解锁
    if self.isLock == 1 then
        lock = 1 
    else
        self.selectEvent:emit()
    end
    local cmd = NewDragonSkillLockCmd.create(lock, {self.m_skillId})
    cmd:send()
end

return DragonSkillAdvancedSubSelectCell