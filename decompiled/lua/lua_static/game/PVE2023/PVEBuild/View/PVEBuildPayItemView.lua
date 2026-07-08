--pve交付道具模块
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()
local PVEBuildPayItemView = class("PVEBuildPayItemView", function()
    return cc.Node:create()
end)

function PVEBuildPayItemView:create(params)
    local view = PVEBuildPayItemView.new()
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildPayItemView_ui"):create(view)
    if view:initView(params) then
        return view
    end
end

function PVEBuildPayItemView:initView(params)
    self.parent = params.parent
    self.model = params.model
    self.cityIndex = params.cityIndex
    self.buildConfig = self.model.buildConfig
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnExplore,getLang("52630366"))--探索
    self.ui.m_lbTili:setString("x1")

    self.ui.m_lblSpe:setString(getLang("52631086"))

    --描述
    self.parent.ui.m_lbDes:setString("lv"..self.buildConfig.level_show .."\n".. getLang(self.buildConfig.desc))

    local items = self:getConsumeArr()
    PVEMapBuildCtl:addItemNode(self.ui.m_nodeItem, items, 1)

    return true
end

--前往
function PVEBuildPayItemView:onClickBtnExplore()
    PVEMapBuildCtl:reqPayItem(self.cityIndex)
    gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
end

function PVEBuildPayItemView:getConsumeArr()
    return self.model:getConsumeArr()
end

function PVEBuildPayItemView:onEnter()
     
end

function PVEBuildPayItemView:onExit( ... )
	
end

return PVEBuildPayItemView