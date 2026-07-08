-- 古迹杀敌排行cell
local DarkCivKillRankCell = class("DarkCivKillRankCell", cc.TableViewCell)

function DarkCivKillRankCell:create()
    local cell = DarkCivKillRankCell.new()
    Drequire("game.darkCivilization.DarkCivKillRankCell_ui"):create(cell, 0)
    return cell
end

function DarkCivKillRankCell:ctor()
    self.control = require('game.darkCivilization.DarkCivilizationCtr').getInstance()
end

function DarkCivKillRankCell:refreshCell(info, idx)
    -- dump(info, "DarkCivKillRankCell:refreshCell", 10)
    self.m_info = info
    self.idx = idx
    self.ui.m_lblRank:setString(self.m_info.rank)
    self.ui.m_nameTitle:setString(string.format("(%s)%s",self.m_info.userInfo.abbr or "", self.m_info.userInfo.name or ""))
    self.ui.m_lblKingdom:setString(getLang("E100208", self.m_info.userInfo.sid))
    self.ui.m_lblKillNum:setString(CC_CMDITOA(atoi(self.m_info.score)))
    self:setHead()
    self.ui.m_spr9Selected:setVisible(self.m_info.userInfo.uid == utils.getSelfUid() and idx == 0)
end

function DarkCivKillRankCell:setHead()
    self.ui.m_picNode:removeAllChildren()
    if self.m_info.userInfo.pic then
        local picName = self.m_info.userInfo.pic .. ".png"
        local pic = CCLoadSprite:call("createSprite", picName, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
        CCCommonUtilsForLua:setSpriteMaxSize(pic, 80)
        self.ui.m_picNode:addChild(pic)

        local picVer = atoi(self.m_info.userInfo.picVer)
        local uid = self.m_info.userInfo.uid
        if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
            self.m_headImgNode = HFHeadImgNode:call("create")
            self.m_headImgNode:call("initHeadImgUrl2", self.ui.m_picNode, CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer), 1.0, 80, true)
        end
    end
end

function DarkCivKillRankCell:onClickHead()
    if self.m_info.userInfo.uid then
        PopupViewController:call("removeAllPopupView")
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("RoleInfoView"), "name")
        dict:setObject(CCString:create(self.m_info.userInfo.uid), "uid")
        LuaController:call("openPopViewInLua", dict)
    end
end

function DarkCivKillRankCell:onRewardButtonClick()
    local idx = tonumber(self.m_info.rank) or 1
    self.control:reqKillRankRewardInfo(idx)
end

return DarkCivKillRankCell