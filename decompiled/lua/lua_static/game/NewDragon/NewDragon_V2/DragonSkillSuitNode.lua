--[[ 
	龙技能套装
 ]]
local DragonSkillSuitNode = class("DragonSkillSuitNode", function ()
	return cc.Layer:create()
end)
DragonSkillSuitNode.__index = DragonSkillSuitNode

function DragonSkillSuitNode:create()
	local view = DragonSkillSuitNode.new()
	CCLoadSprite:call("loadDynamicResourceByName", "DragonSkill_Ext_face")
	Drequire("game.NewDragon.NewDragon_V2.DragonSkillSuitNode_ui"):create(view)
    self.actCtl = require("game.NewDragon.NewDragon_V2.DragonSkillSuitControler").getInstance()
	view:initView()
	return view
end

function DragonSkillSuitNode:initView()
	registerTouchHandler(self)
    self:setSwallowsTouches(true)
	return true
end

function DragonSkillSuitNode:onTouchBegan(x, y)
	self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInside(self, x, y) then
        return true
    end
    return false
end

function DragonSkillSuitNode:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonSkillSuitNode:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if isTouchInside(self, x, y) then
		local view = Drequire("game.NewDragon.NewDragon_V2.DragonSkillSuitInfoView"):create(self.info)
        PopupViewController:addPopupView(view)
    end
end

function DragonSkillSuitNode:refreshCell(info, idx)
	self.info = info
    self.ui.m_sprSuit:setSpriteFrame(CCLoadSprite:call("loadResource", self.info.suitIcon .. ".png"))

    local cfgMaxNum = self.actCtl:getSuitMaxCfgNum(self.info.suitId)
    self.ui.m_lblSuitNum:setString(string.format("%d/%d", self.info.suitNum, cfgMaxNum))
end

function DragonSkillSuitNode:onEnter()
	
end
function DragonSkillSuitNode:onExit()
	
end

return DragonSkillSuitNode
