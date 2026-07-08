local FestivalActivitiesMercenarySquadTaskListCell =class("FestivalActivitiesMercenarySquadTaskListCell",
    function()
        return cc.Layer:create()
    end
)

FestivalActivitiesMercenarySquadTaskListCell.__index = FestivalActivitiesMercenarySquadTaskListCell

function FestivalActivitiesMercenarySquadTaskListCell:create(idx)
    local ret = FestivalActivitiesMercenarySquadTaskListCell.new()
    require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadTaskListCell_ui"):create(ret)
    self.msCtrl = require("game.FestivalActivities.MercenarySquad.FestivalActivitiesMercenarySquadController").getInstance()
    return ret
end

function FestivalActivitiesMercenarySquadTaskListCell:refreshCell(info, idx)
    self.m_info = info
    self:setIndexNumTxt(idx)
    self.ui.m_lblDes1:setString(self.m_info.name or "")
    self:setHead()
    local taskInfo = self.msCtrl:getLinkTaskInfoById(self.m_info.taskId)
    self.ui.m_lblDes2:setString(getLang(taskInfo.description, self.m_info.config))
    self.ui.m_lblDes3:setString(getLang("42804545", self.m_info.value, self.m_info.config))
    local isFin = atoi(self.m_info.value) >= atoi(self.m_info.config)
    self.ui.m_lblDes4:setVisible(isFin)
    self.ui.m_lblDes5:setVisible(not isFin)
    self.ui.m_progress:setScaleX(math.max(0, math.min(1, tonumber(self.m_info.value)/tonumber(self.m_info.config))))
end

function FestivalActivitiesMercenarySquadTaskListCell:setIndexNumTxt(idx)
    local lbl = cc.LabelBMFont:create(tostring(idx+1), "pve_fnt_title.fnt")
    lbl:setScale(0.8)
    lbl:setAnchorPoint(cc.p(0.5, 0.5))
    self.ui.m_nodeNum:removeAllChildren()
    self.ui.m_nodeNum:addChild(lbl)
end

function FestivalActivitiesMercenarySquadTaskListCell:onEnter()
    
end

function FestivalActivitiesMercenarySquadTaskListCell:onExit()
    
end

function FestivalActivitiesMercenarySquadTaskListCell:setHead()
    self.ui.m_picNode:removeAllChildren()
    if self.m_info.pic then
        local picName = self.m_info.pic .. ".png"
        local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        CCCommonUtilsForLua:setSpriteMaxSize(pic, 80)
        self.ui.m_picNode:addChild(pic)

        local picVer = atoi(self.m_info.picVer)
        local uid = self.m_info.uid
        if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
            self.m_headImgNode = HFHeadImgNode:call("create")
            self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 80, true)
        end
    end
end

return FestivalActivitiesMercenarySquadTaskListCell
