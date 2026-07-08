local DragonSkillSuitInfoView = class("DragonSkillSuitInfoView",
    function()
        return PopupBaseView:create()
    end
)
DragonSkillSuitInfoView.__index = DragonSkillSuitInfoView

local function addTestColor(node, color)
    if not color then
     color = 127
    end
    local size = node:getContentSize()
    local layer = cc.LayerColor:create(cc.c4b(color, color, color, 127), size.width, size.height)
    node:addChild(layer, -1)
end

function DragonSkillSuitInfoView:create(params)
    local view = DragonSkillSuitInfoView.new()
    Drequire("game.NewDragon.NewDragon_V2.DragonSkillSuitInfoView_ui"):create(view)
	self.actCtl = require("game.NewDragon.NewDragon_V2.DragonSkillSuitControler").getInstance()
    if view:initView(params) then
        return view
    end
    return ret
end

function DragonSkillSuitInfoView:initView(params)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	self:refreshView(params)
    return true
end

function DragonSkillSuitInfoView:setCloseCallback(callback)
    -- body
    self.m_callback = callback
end

function DragonSkillSuitInfoView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function DragonSkillSuitInfoView:onEnter()
    
end

function DragonSkillSuitInfoView:onExit()
   if self.m_callback then
    self.m_callback()
   end
end

function DragonSkillSuitInfoView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function DragonSkillSuitInfoView:onTouchMoved(x, y)
    self.touchedInView = false
end

function DragonSkillSuitInfoView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

function DragonSkillSuitInfoView:refreshView(data)
	self.data = data
	self.ui.m_sprSuit:setSpriteFrame(CCLoadSprite:call("loadResource", self.data.suitIcon .. ".png"))
	local cfgMaxNum = self.actCtl:getSuitMaxCfgNum(self.data.suitId)
    self.ui.m_lblSuitName:setString(string.format("%s(%d/%d)", getLang(self.data.suitName), self.data.suitNum, cfgMaxNum))

	local arrCfgs = self.actCtl:getSuitDataById(self.data.suitId)
	for i, v in ipairs(arrCfgs) do
		if atoi(arrCfgs[i].activited_num) <= self.data.suitNum then
			arrCfgs[i]["is_act"] = true
		else
			arrCfgs[i]["is_act"] = false
		end
	end
	self.ui:setTableViewDataSource("m_effectTable", arrCfgs)
end

return DragonSkillSuitInfoView

