local DragonSkillIconCell = class("DragonSkillIconCell",function()
    return cc.Layer:create()
    end)

function DragonSkillIconCell:ctor(index)
	Drequire("game.NewDragon.NewDragon_V2.DragonSkillIconCell_ui"):create(self, 0)
    self.controller =  require("game.NewDragon.NewDragon_V2.DragonSoulTreasureCtr").getInstance()
end

function DragonSkillIconCell:create(index)
	local node = DragonSkillIconCell.new(index)
	if node:initNode() then return node end
end

function DragonSkillIconCell:initNode( )   
   
    -- local isPad = CCCommonUtilsForLua:isIosAndroidPad() 
    -- if isPad then
    --     self:setScale(1)
    -- end
      
	return true
end
function DragonSkillIconCell:onTouchBegan(x, y)
    if isTouchInside(self,x,y) then
        return true
    end
end

function DragonSkillIconCell:onTouchEnded(x, y)
    local curView = PopupViewController:call("getCurrentPopupView")
    self.descNode = curView:getChildByTag(1000)
    if not self.descNode then       
        local name = getLang(CCCommonUtilsForLua:call("getPropById",  self.skillId, "name"))
        local desc = CCCommonUtilsForLua:call("getPropById",  self.skillId, "desc_long")
        local descNum = DragonController:call("getPropById",  self.skillId, "desc_num")

        local content = getLang(desc, descNum).."%"
        self.descNode =  CommonItemDescNode:call("create", name, content, false)
        curView:addChild(self.descNode)
        self.descNode:setTag(1000)
        self.descNode:setVisible(false)
        -- local pos = curView:convertToNodeSpace(cc.p(self:getPositionX(),self:getPositionY()))
        self.descNode:setAnchorPoint(cc.p(0.5,0)) 
    end
    self.descNode:setVisible(not  self.descNode:isVisible())
    self.descNode:setPosition(cc.p(x,y))
end

function DragonSkillIconCell:refreshCell(info, idx)
    self.skillId = info.skillId
    self.controller:createDragonSkillInfoShow(info.skillId, 90, self.ui.m_nodeItem,true)
end
     
function DragonSkillIconCell:createDragonSkill(skillId,parentNode)
	local pic = CCCommonUtilsForLua:call("getIcon",skillId)
    local sf = CCLoadSprite:call("getSF", pic)
    if sf == nil then
        pic = "dragon_skill_1.png"
    end

    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 85, true)
    local quality = CCCommonUtilsForLua:call("getPropById", skillId, "quality")
    local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", tonumber(quality))
    local sprBg = CCLoadSprite:call("createSprite", colorBg)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 90, true)
    parentNode:removeAllChildren()
    parentNode:addChild(sprBg)
    parentNode:addChild(spr)
end

function DragonSkillIconCell:onEnter( )
end

function DragonSkillIconCell:onExit( )
end

return DragonSkillIconCell