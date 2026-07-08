
local supperClass = require('game.TheHeavens.TheHeavensHeroCell')

local TheHeavensHeroCellV2 = class("TheHeavensHeroCellV2", supperClass)

local HERO_TAB_TYPE = {
    HERO_TAB_ALL     = 0, -- 全部
    HERO_TAB_COMBAT  = 1, -- 战斗
    HERO_TAB_DEV     = 2, -- 发展
    HERO_TAB_SUPPORT = 3, -- 辅助
}

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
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

function TheHeavensHeroCell_ui:onLockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLockClick", pSender, event)
end

function TheHeavensHeroCell_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end


function TheHeavensHeroCellV2:ctor(data, idx)
    local ret = self
	TheHeavensHeroCell_ui:create(ret,nil,nil, "TheHeavensHeroCellV2.ccbi")
	if ret:initView(data, idx) then
		return ret
    end
    return nil
end

function TheHeavensHeroCellV2:onLockClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end

    local isHero = self.headType == 0
    CCCommonUtilsForLua:call("flyHint", "", "", isHero and getLang("683845") or getLang("683846"))
end

function TheHeavensHeroCellV2:onAddClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if self.headType == 0 then
        require("game.hero.HeroManager").showGetHeroMethodViewByHeroId(self.headId)
    else
        DragonController:showGetDragonMethodViewByBaseId(self.headId)
    end
end

function TheHeavensHeroCellV2:setData(data, idx)
    supperClass.setData(self, data, idx)

    self:handleZeroID(data, idx)
    self:handleNotOwnID(data, idx)
end

function TheHeavensHeroCellV2:handleNotOwnID(data, idx)
    local is_ownhero = true
    if atoi(self.headId) > 0 then
        local isHero = self.headType == 0

        if isHero then -- 英雄
            if self.thCtrl:isHaveHero(self.headId) then
                self:addHeroEffect(self.ui.m_nodeEffect)
            else
                is_ownhero = false
            end
        else -- 龙
            is_ownhero = self.thCtrl:isHaveDragon(self.headId)
        end
    end

    self.ui.m_sprPlus:setVisible(not is_ownhero)
    self.ui.m_addBtn:setVisible(not is_ownhero)
    self.ui.m_addBtn:setOpacity(200)
end

function TheHeavensHeroCellV2:handleZeroID(data, idx)
    local isZero = atoi(self.headId) == 0

    self.ui.m_downNode:setVisible(not isZero)
    self.ui.m_zeroabel:setVisible(isZero)
    self.ui.m_lockSpr:setVisible(isZero)
    self.ui.m_lockBtn:setVisible(isZero)
    self.ui.m_lockBtn:setOpacity(200)
    self.ui.m_centerBg:setVisible(not isZero)
    self.ui.m_centerBg2:setVisible(not isZero)

    if isZero then
        local isHero = self.headType == 0
        local zeroIcon = self:getZeroIcon(isHero)

        if isHero then -- 英雄
            -- local level = data.level
            -- self.ui.m_zeroabel:setString(string.format( "%sLv.%d", getLang("9200264"),level))
        else -- 龙
        end
    else
    end
    self:showNode("m_zeroIcon", isZero)
end

function TheHeavensHeroCellV2:getZeroIcon(isHero)
    local heroIcon = self.ui.m_zeroIcon
    local frameName = isHero and "heroIcon.png" or "cave_v2_01.png"

    if isHero then
        CCLoadSprite:call("loadDynamicResourceByName", "DragonCave_V2_face")
    end

    if not heroIcon then
        local heroIcon = utils.getSafeSprite( frameName,"blankFrame.png" )
        self.ui.m_node:addChild(heroIcon)
        self.ui.m_zeroIcon = heroIcon
    else
        self.ui.m_zeroIcon:setSpriteFrame(utils.getSafeSpriteFrame(frameName,"blankFrame.png"))
    end
    
    return heroIcon
end

return TheHeavensHeroCellV2