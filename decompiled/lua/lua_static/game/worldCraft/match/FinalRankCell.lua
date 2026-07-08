local FinalRankCell = class("FinalRankCell", cc.TableViewCell)

function FinalRankCell:create()
    local cell = FinalRankCell.new()
    Drequire("game.worldCraft.match.FinalRankCell_ui"):create(cell, 0)
    cell.ui.m_detailBtn:setSwallowsTouches(false)

    return cell
end

function FinalRankCell:refreshCell(info, idx)
    self.info = info

    local name = string.join("", "#", info.kingdom, " ", info.name)
    self.ui.m_text1:setString(name)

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
    self.ui.m_headNode:removeAllChildren()
    self.ui.m_headNode:addChild(headIcon)

    self.ui.m_sprBG1:setVisible(false)
    self.ui.m_sprBG2:setVisible(false)
    self.ui.m_sprBG3:setVisible(false)
    self.ui.m_numText:setVisible(false)
    self.ui.m_numspr1:setVisible(false)
    self.ui.m_numspr2:setVisible(false)
    self.ui.m_numspr3:setVisible(false)

    if idx == 0 then
        self.ui.m_sprBG1:setVisible(true)
        self.ui.m_numspr1:setVisible(true)
    elseif idx == 1 then
        self.ui.m_sprBG2:setVisible(true)
        self.ui.m_numspr2:setVisible(true)
    elseif idx == 2 then
        self.ui.m_sprBG3:setVisible(true)
        self.ui.m_numspr3:setVisible(true)
    else
        self.ui.m_numText:setVisible(true)
        self.ui.m_numText:setString(tostring(idx + 1))
    end
end

function FinalRankCell:onClickDetail()
    if self.info.teamUid and self.info.teamUid ~= "" then
        local view = Drequire("game.worldCraft.match.TeamMemberView").new(self.info.teamUid)
        PopupViewController:addPopupView(view)
    end
end

return FinalRankCell