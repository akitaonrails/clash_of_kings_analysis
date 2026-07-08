local ScienceMainView = class("ScienceMainView", PopupBaseView)

ccb["WorldCraftScienceOwner"] = ccb["WorldCraftScienceOwner"] or {}

local TabConfig = 
{
    -- {["icon"] = "icon_military", ["name"] = "45000381"},
    {["icon"] = "temp_icon", ["name"] = "45000382"},
    {["icon"] = "icon_science_attack", ["name"] = "45000383"},
    -- {["icon"] = "ico_account", ["name"] = "45000384"},
}

function ScienceMainView:create()
    local view = ScienceMainView.new()
    Drequire("game.worldCraft.science.ScienceMainView_ui"):create(view, 1)
    if view:initView() then return view end
end

function ScienceMainView:ctor()
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
    self.ctrl:lazyInitSciData()
end

function ScienceMainView:initView()
    self.animationManager = ccb["WorldCraftScienceOwner"]["mAnimationManager"]
    self.ctrl:reqScienceData()

    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_SCIENCE)
    
    for index, data in ipairs(TabConfig) do
        local icon = CCLoadSprite:call("createSprite", data.icon .. ".png")
        self.ui["m_iconNode" .. index]:addChild(icon)
        self.ui["m_nameLabel" .. index]:setString(getLang(data.name))
    end

    return true
end

function ScienceMainView:onEnter()
    UIComponent:call("showPopupView", 0)

    self:setTitleName(getLang("45000226"))

    local function callback()
		self.animationManager:runAnimationsForSequenceNamed("Loop")
	end
    self.animationManager:setAnimationCompletedCallback(callback)
    self.animationManager:runAnimationsForSequenceNamed("FadeIn")  
end

function ScienceMainView:onExit()

end

function ScienceMainView:setCallback(tab)
    local function callback()
        local treeView = Drequire("game.worldCraft.science.ScienceTreeView"):create(tab)
        if treeView then
            PopupViewController:addPopupInView(treeView)
        end
	end
    
    self.animationManager:setAnimationCompletedCallback(callback)
    self.animationManager:runAnimationsForSequenceNamed("FadeOut")
end

function ScienceMainView:onBtn1Click()
    self:setCallback(1)
end

function ScienceMainView:onBtn2Click()
    self:setCallback(2)
end

function ScienceMainView:onBtn3Click()
    self:setCallback(3)
end

function ScienceMainView:onBtn4Click()
    self:setCallback(4)
end

return ScienceMainView