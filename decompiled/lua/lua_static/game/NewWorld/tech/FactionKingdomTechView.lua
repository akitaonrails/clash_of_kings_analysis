--纷争科技界面

local FactionKingdomTechView = class("FactionKingdomTechView", function ()
	return PopupBaseView:create()
end)


function FactionKingdomTechView:create(viewSize)
    local view = FactionKingdomTechView.new()
    Drequire("game.NewWorld.tech.FactionKingdomTechView_ui"):create(view, 0)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function FactionKingdomTechView:initView(viewSize)
	CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.ctl = require("game.NewWorld.tech.FactionKingdomTechController").getInstance()
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTechNight_face")
	CCLoadSprite:call("doResourceByCommonIndex", 5, true)
	CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "science2")
    CCLoadSprite:call("loadDynamicResourceByName", "science3")
    return true
end

function FactionKingdomTechView:onEnter()
    self:setTitleName(getLang("52248151"))
    registerScriptObserver(self, self.updateView, "FactionKingdomTech_Get_Data")
    self.ctl:reqGetData()
end

function FactionKingdomTechView:onExit()
    unregisterScriptObserver(self, "FactionKingdomTech_Get_Data")
end

function FactionKingdomTechView:updateView()
    -- dump("刷新界面数据")
    --是否能显示推荐按钮
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_recBtn, getLang("52248152")) 

    local curFactionState = self.m_ctrl:getFactionState()
    self.ui.m_recBtn:setVisible(self.ctl:canShowRecBtn() and curFactionState ~= FACTION_STATE.FIGHTING_STATE and curFactionState ~= FACTION_STATE.AWARD_STATE)
    --获取代币的数量
    self.ui.m_costNum:setString( getLang("52248164", self.ctl:getItemNumById(self.ctl:getItemCostsId())) )
    --设置科技数据
    self.data = self.ctl:getTechDataForView()
    -- dump(self.data)

    utils.resetItemIcon(self.ui.m_pSpriteItemPrice,self.ctl:getItemCostsId())
    -- CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.ctl:getItemCostsId()), self.ui.m_iconNode, CCSizeMake(65, 65))
    -- dump(self.data)
    local viewSize = self:getContentSize()
    self.ui.m_List:setViewSize(cc.size(viewSize.width, viewSize.height-185))
    self.ui:setTableViewDataSource("m_List", self.data)
end

--跳转到推荐
function FactionKingdomTechView:onRecBtnClick()
    -- dump(self.data)
    self.ctl:openTechRecView(self.data)
end

return FactionKingdomTechView