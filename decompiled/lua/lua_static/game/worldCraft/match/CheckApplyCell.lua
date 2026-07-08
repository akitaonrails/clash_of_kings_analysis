local CheckApplyCell = class("CheckApplyCell", cc.TableViewCell)

function CheckApplyCell:create()
    local cell = CheckApplyCell.new()
    Drequire("game.worldCraft.match.CheckApplyCell_ui"):create(cell, 0)
    return cell
end

function CheckApplyCell:refreshCell(info, idx)
    self.info = info
    self.ui.m_nameLabel:setString(info.name)
    self.ui.m_powerLabel:setString(getLang("108602", CC_CMDITOA(info.power)))

    self.ui.m_agreeBtn:setSwallowsTouches(false)
    self.ui.m_refuseBtn:setSwallowsTouches(false)

    local newBanner = CCCommonUtilsForLua:changeFlagByRegCountryCOK(info.banner)
    local banner = CCCommonUtilsForLua:call("getCountryIconByName", newBanner)
    local sf = CCLoadSprite:call("loadResource", banner)
    if sf then
        self.ui.m_bannerIcon:setSpriteFrame(sf)
    end

    local info_pic      = info.pic
	local info_picVer   = atoi(info.picVer)
	local info_uid      = info.uid
	local info_picfraId = info.picfraId or ""
	
	local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 88)				
    headIcon:removeChildByTag(666)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(headIcon)
end

function CheckApplyCell:onClickAgree()
    if self.info.agreeCb then
        self.info.agreeCb(self.info.uuid)
    end
end

function CheckApplyCell:onClickRefuse()
    if self.info.refuseCb then
        self.info.refuseCb(self.info.uuid)
    end
end

return CheckApplyCell