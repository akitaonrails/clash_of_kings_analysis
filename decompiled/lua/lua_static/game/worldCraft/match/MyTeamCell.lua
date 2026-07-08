local MyTeamCell = class("MyTeamCell", cc.TableViewCell)

function MyTeamCell:create()
    local cell = MyTeamCell.new()
    Drequire("game.worldCraft.match.MyTeamCell_ui"):create(cell, 0)
    return cell
end

function MyTeamCell:refreshCell(info, idx)
    self.info = info
    self.ui.m_nameLabel:setString(info.name)
    self.ui.m_powerLabel:setString(getLang("108602", CC_CMDITOA(info.power)))

    self.ui.m_expireBtn:setSwallowsTouches(false)
    local selfUid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    self.ui.m_expireBtn:setVisible(info.expire and info.uid ~= selfUid)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_expireBtn, getLang("45000319"))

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
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(headIcon)

    local mineUid = PlayerInfoController:getUid()
    if info.uid == mineUid then
        self.ui.m_specifyBg:setVisible(true)
        self.ui.m_normalBg:setVisible(false)
    else
        self.ui.m_specifyBg:setVisible(false)
        self.ui.m_normalBg:setVisible(true)
    end

    if info.captain == "1" then
        self.ui.m_capStar:setVisible(true)

        if info.uid == selfUid then
            self.ui.m_expireBtn:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_expireBtn, getLang("45000318"))
        end
    else
        self.ui.m_capStar:setVisible(false)
    end
end

function MyTeamCell:onClickExpire()
    if self.info.captain == "1" then
        if self.info.leaveCb then
            local confirm = function() self.info.leaveCb() end
            YesNoDialog:call("showYesNoFun", getLang("138683"), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
        end
    else
        if self.info.expireCb then
            self.info.expireCb(self.info.uid)
        end
    end
end

return MyTeamCell