--pve探索模块
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEBuildEventView = class("PVEBuildEventView", function()
    return cc.Node:create()
end)

function PVEBuildEventView:create(params)
    local view = PVEBuildEventView.new()
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildEventView_ui"):create(view)
    if view:initView(params) then
        return view
    end
end

function PVEBuildEventView:initView(params)
    self.parent = params.parent
    self.model = params.model
    self.cityIndex = params.cityIndex
    self.buildConfig = self.model.buildConfig
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnExplore,getLang("52630366"))--探索
    self.ui.m_lbTili:setString("x1")

     --描述
     self.parent.ui.m_lbDes:setString("lv"..self.buildConfig.level_show .."\n".. getLang(self.buildConfig.desc))

    return true
end

--前往
function PVEBuildEventView:onClickBtnExplore()
    local instance = PVEMapController:call("getInstance")
    instance:call("reqMyMarchCommand", self.cityIndex, PVEMapConst.MarchType.PVE_WORLD_EXPLORE)
    gNotifierCenter:trigger("MSG_PVEBuildCommonView_closeSelf")
end

function PVEBuildEventView:onEnter()
     
end

function PVEBuildEventView:onExit( ... )
	
end

return PVEBuildEventView