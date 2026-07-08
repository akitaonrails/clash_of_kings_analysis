local SkyOptionBuildInfoCell = class("SkyOptionBuildInfoCell", function()
    return cc.Layer:create()
end)

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

function SkyOptionBuildInfoCell:create(parent)
     CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build1_face")
    local ret = SkyOptionBuildInfoCell.new()
    Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyOptionBuildInfoCell_ui"):create(ret, 7)
    ret:initView(parent)
    return ret
end

function SkyOptionBuildInfoCell:initView(parent)
    self.m_campCtrl = SBFCampCtrl.getInstance()
    self.m_parent = parent
end 


function SkyOptionBuildInfoCell:refreshCell(info, idx)
    
    self.buildInfo = info.buildInfo
    self.buildIndex = info.index
    self.sky_build_id = info.sky_build_id
    local data =  skyController:getSkySelecttableBuildData(self.buildInfo.optionId)
    self.m_data = data
    
    self.ui.m_nameLabel:setString(getLang(data.name))
    self.ui.m_desLabel:setString(getLang(data.des))
     
    local spr = CCLoadSprite:createSprite(string.format("%s.png", self.m_data.pic))
     
    self.ui.m_pNodePic:removeAllChildren()
    spr:setScale(0.2)
    self.ui.m_pNodePic:addChild(spr)

    local pt = WorldController:call("getPointByIndex", tonumber(self.buildInfo.pointId))
    local temp = string.join("", tostring(pt.x), ",", tostring(pt.y))
    self.ui.m_teamTargetPosTxt1:setString(temp)

    
    self.ui.m_statusTxt:setString(self.buildInfo.cityDef.."/"..self.buildInfo.cityDefMax)
    local scale =  tonumber(self.buildInfo.cityDef)/tonumber(self.buildInfo.cityDefMax)

    scale = math.min(1,scale)
    scale = math.max(0,scale)

    self.ui.m_bar:setScaleX(scale)
end

function SkyOptionBuildInfoCell:onEnter(  )
    
end

function SkyOptionBuildInfoCell:onExit(  )
    
end

function SkyOptionBuildInfoCell:onBtnGo(  )
     
    local point = WorldController:call("getPointByIndex", tonumber(self.buildInfo.pointId))
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        WorldMapView:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true,tonumber(self.buildInfo.pointId))
    end
    PopupViewController:call("removeAllPopupView")
    
end

return SkyOptionBuildInfoCell
