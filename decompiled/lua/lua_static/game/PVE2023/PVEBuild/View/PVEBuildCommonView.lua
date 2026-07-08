--pve建筑通用面板
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()
local Bg1Height = 650
local Bg1Width = 570
local TitleOffset = -28
local Bg2Height = 470
local Bg2Width = 510
local Bg2Offset = -65
local ShareNodeOffset = -210

local PVEBuildCommonView = class("PVEBuildCommonView", function()
    return PopupBaseView:create()
end)

function PVEBuildCommonView:ctor(cityIndex)
    self.cityIndex = cityIndex
end

function PVEBuildCommonView:create(params)
    local view = PVEBuildCommonView.new(params)
    Drequire("game.PVE2023.PVEBuild.View.PVEBuildCommonView_ui"):create(view)
    if view:initNode(params) then
        return view
    end
end

function PVEBuildCommonView:initNode(params)
    registerTouchHandler(self)
    self.openSubView = false
    self.cityIndex = params.index
    self.moduleType = params.moduleType
    self.model = require(PVEMapBuildCtl:getModelByModuelType(params.moduleType)):create()
    PVEMapCtl:reqPointDetail( self.cityIndex)
    -- self:fitViewHeight(200)
    return true
end

function PVEBuildCommonView:refreshUI(tbl)
    self.model:setAllData(tbl)
    local buildInfo = self.model.buildData
    local buildConfig = self.model:getBuildConfig(buildInfo.buildId)
    self.model:getModuleConfig(buildInfo.buildModuleId)
    --建筑图标
    self.ui.m_nodeBuild:removeAllChildren()
    local posunstr = buildInfo.buildState ==  PVEMapConst.BUILD_STATE.DONATE and "_posun" or ""
    local pic = CCLoadSprite:createSprite(buildConfig.icon..posunstr..".png")
    CCCommonUtilsForLua:call('setSpriteMaxSize',  pic, 220, true)
    self.ui.m_nodeBuild:addChild(pic)
    --描述
    local desc = getLang(buildConfig.desc)
    self.ui.m_lbDes:setString(desc)
    --建筑名称
    self.ui.m_lbName:setString(getLang(buildConfig.name))
    --坐标
    local instance =  PVEMapController:call("getInstance")
    local point = instance:call("getTilePtByIndex",self.cityIndex)
    self.ui.m_lbCoordinate:setString(string.format("(%d,%d)", point.x, point.y))

    local params = {
        parent = self,
        model = self.model,
        cityIndex = self.cityIndex
    }
    self.subView = Drequire(PVEMapBuildCtl:getViewByModuelType(self.moduleType)):create(params)
    self.ui.m_nodeSubView:addChild(self.subView)
end

function PVEBuildCommonView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_bg1, x, y) then
        return true
    end

    return false
end

function PVEBuildCommonView:onTouchMoved(x, y)

end

function PVEBuildCommonView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_bg1, x, y) and not self.openSubView then
        self:call("closeSelf")
    end
end

function PVEBuildCommonView:closeSelf()
    self:call("closeSelf")
end

function PVEBuildCommonView:isOpenSubView(isOpen)
    self.openSubView = isOpen
end

function PVEBuildCommonView:onEnter()
    gNotifierCenter:listen("MSG_PVE_WORLD_GET_DETAIL", self.refreshUI, self)
    gNotifierCenter:listen("MSG_PVEBuildCommonView_closeSelf", self.closeSelf, self)
end

function PVEBuildCommonView:onExit()
    gNotifierCenter:ignoreScope(self)
end

function PVEBuildCommonView:fitViewHeight(heightOffset)
    local Bg1HeihgtNew = Bg1Height + heightOffset
    self.ui.m_bg1:setContentSize(cc.size(Bg1Width, Bg1HeihgtNew))
    self.ui.m_nodeTitle:setPositionY(Bg1HeihgtNew+TitleOffset)
    local Bg2HeihgtNew = Bg2Height + heightOffset
    self.ui.m_bg2:setContentSize(cc.size(Bg2Width, Bg2HeihgtNew))
    self.ui.m_bg2:setPositionY(Bg1HeihgtNew+Bg2Offset)
    self.ui.m_sharedNode:setPositionY(Bg1HeihgtNew+ShareNodeOffset)
    self.ui.m_sprCor1:setPositionY(self.ui.m_sprCor1:getPositionY() + heightOffset)
    self.ui.m_sprCor2:setPositionY(self.ui.m_sprCor2:getPositionY() + heightOffset)
end

return PVEBuildCommonView
