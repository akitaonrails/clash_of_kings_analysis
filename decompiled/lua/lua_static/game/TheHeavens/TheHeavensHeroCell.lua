local TheHeavensHeroCell = class("TheHeavensHeroCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensHeroCell.__index = TheHeavensHeroCell

local HERO_TAB_TYPE = {
    HERO_TAB_ALL     = 0, -- 全部
    HERO_TAB_COMBAT  = 1, -- 战斗
    HERO_TAB_DEV     = 2, -- 发展
    HERO_TAB_SUPPORT = 3, -- 辅助
}

local CustomUtility = Drequire("Editor.CustomUtility")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local TheHeavensHeroCell_ui = Drequire("game.TheHeavens.TheHeavensHeroCell_ui")

function TheHeavensHeroCell_ui:create(owner, viewType, paramTable, ccbName)
	local ret = TheHeavensHeroCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi(ccbName, ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end


function TheHeavensHeroCell:ctor(data, idx)
    local ret = self
	TheHeavensHeroCell_ui:create(ret,nil,nil, "TheHeavensHeroCell.ccbi")
	if ret:initView(data, idx) then
		return ret
    end
    return nil
end

function TheHeavensHeroCell:initView(data, idx)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    self:setData(data, idx)
    return true
end

function TheHeavensHeroCell:setData(data, idx)
    self.info = data
    self.parent = data.parent
    self.headId = tostring(data.headId)
    self.showType = data.showType 
    self.headType = data.type
    self.idx = idx
    self.ui.m_headNode:removeAllChildren()

    self.ui.m_node:setVisible(self.showType == 0)
    self.ui.m_nodeSelect:setVisible(self.showType == 1)
    self.ui.m_nodeInfo:setVisible(self.showType == 0)
    self.ui.m_sprPlus:setVisible(self.headId == "" and self.showType == 0)
    
    if atoi(self.headId) > 0 then
        
        self.ui.m_nodeEffect:removeAllChildren()
        local level = data.level
        local headIcon,configGroup,picParam,sprSize = nil,"","",80 
        local isHero = self.headType == 0
        local isNeg = false
        
        if isHero then -- 英雄
            configGroup = "general_base"
            headIcon = HeroManager.createHeroHead(self.headId)
            picParam = "type"
            self.ui.m_lblBuffDes:setString(getLang("52027134"))
            self.ui.m_lblBuffNum:setString(string.format( "+%s%%", data.value * 100))
            if self.thCtrl:isHaveHero(self.headId) then
                self:addHeroEffect(self.ui.m_nodeEffect)
            end
        else -- 龙
            configGroup = "dragon_base"
            local head_icon = CCCommonUtilsForLua:getPropByIdGroup(configGroup, self.headId, "head_icon")
            headIcon = CCLoadSprite:createSprite(head_icon .. ".png");
            picParam = "color"
            sprSize = 60
            self.ui.m_lblBuffDes:setString(getLang("52027135"))
            self.ui.m_lblBuffNum:setString(string.format( "-%s%%", data.value * 100))
            isNeg = true
        end
        self:showNode("m_timeicon",isNeg)
        self:showNode("m_boxicon",not isNeg)
        
        self:showNode("m_Bg1_1",not isHero)
        self:showNode("m_Bg1_2",not isHero)
        self:showNode("m_Bg2_1",isHero)
        self:showNode("m_Bg2_2",isHero)
        headIcon:setAnchorPoint(0.5, 0.5)
        CCCommonUtilsForLua:setSpriteMaxSize(headIcon, sprSize, false)
        
        self.ui.m_headNode:addChild(headIcon)
        local name  = CCCommonUtilsForLua:getPropByIdGroup(configGroup, self.headId, "name")
        self.ui.m_nameLabel:setString(getLang(name))
        self.ui.m_lvLabel:setString(string.format( "Lv.%d", level))

        local bgConfigParam = CCCommonUtilsForLua:getPropByIdGroup(configGroup, self.headId, picParam)
        local sf = CCLoadSprite:call("getSF", string.format("newHero2_head_bg_%s.png",bgConfigParam))
        if sf then
            self.ui.m_colorSprite:setSpriteFrame(sf)
        end
    end

    self.ui.m_upChooseDes:setString(self.headType == 0 and getLang("52027136") or getLang("52027137"))
    self.ui.m_heroSpr:setVisible(self.headId == "0" and self.headType == 0)
    self.ui.m_dragonSpr:setVisible(self.headId == "0" and self.headType == 1)
    
end
function TheHeavensHeroCell:showNode(nodename, visibleFlag)
    if self.ui[nodename] then
        self.ui[nodename]:setVisible(visibleFlag)
    end
end

function TheHeavensHeroCell:addHeroEffect(parentNode, blingScale)
    for j=0,2 do
        local particle = ParticleController:call("createParticle", "LordSuitY_"..tostring(j))
        particle:setScale(blingScale or 1)
        particle:setContentSize(cc.size(99999,99999))
        parentNode:addChild(particle, -1)
    end
end

function TheHeavensHeroCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if self.showType == 0 and self.headType ==0 and isTouchInsideVis(self.ui.m_colorSprite, x, y) and self.parent:isVisible() then
        return true
    end
    return false
end

function TheHeavensHeroCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function TheHeavensHeroCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if self.showType == 0 and self.headType ==0 and isTouchInsideVis(self.ui.m_colorSprite, x, y) and self.parent:isVisible() and self.thCtrl.exploreStatus == 0 then
        local dict = CCDictionary:create()
        dict:setObject(CCInteger:create(self.idx ), "selectHeroIndex")
        CCSafeNotificationCenter:postNotification("msg_TheHeavensHeroCell_touch", dict)
    end
end

function TheHeavensHeroCell:openSelectView()
    local type = self.headType == 0 and SOILDERTYPE.HERO or SOILDERTYPE.DRAGON
    local selectIndex = type == SOILDERTYPE.DRAGON and self.thCtrl.selectIndex or -1
    local luckyConfigDict = self.thCtrl:getLuckyConfigDict()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("OpenBattleHeroSelectView"), "name")
    dict:setObject(CCString:create(type), "type")
    dict:setObject(CCString:create(selectIndex), "selectIndex")
    dict:setObject(CCString:create(HERO_TAB_TYPE.HERO_TAB_ALL), "heroTabType")
    dict:setObject(CCString:create("false"), "isFormation")
    dict:setObject(CCString:create(self.headId), "heroId")
    dict:setObject(CCString:create("true"),"ignoreState")
    if luckyConfigDict ~= nil then
        dict:setObject(luckyConfigDict,"extraParams")
    end
    LuaController:call("openPopViewInLua", dict)
end

function TheHeavensHeroCell:onEnter()
    
end

function TheHeavensHeroCell:onExit()
    
end

return TheHeavensHeroCell
