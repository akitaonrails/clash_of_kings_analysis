local RoomListCell = class("RoomListCell", cc.TableViewCell)

function RoomListCell:create()
    local cell = RoomListCell.new()
    Drequire("game.Battlefield.room.RoomListCell_ui"):create(cell, 0)
    return cell
end

function RoomListCell:ctor()
    self.ctrl = require("game.Battlefield.room.RoomManager").getInstance()
end

function RoomListCell:refreshCell(info, idx)
    self.info = info

    local info_pic      = info.pic
    local info_picVer   = atoi(info.picVer)
    local info_uid      = info.uid
    local info_picfraId = info.picfraId or ""
    
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 75)				
    headIcon:removeChildByTag(666)
    self.ui.m_headNode:addChild(headIcon)

    local nameStr = ""
    if info.abbr ~= "" then
        nameStr = string.join("", "(", info.abbr, ")")
    end

    nameStr = string.join("", nameStr, info.name, "(#", info.kingdom, ")")
    self.ui.m_text1:setString(nameStr)

    --***的房间
    -- self.ui.m_text2:setString(getLang("52098324", info.name))

    local roomStr = string.join("", getLang("52098312"), " : ", info.id)    --52098312=房间号
    self.ui.m_text2:setString(roomStr)
    --人数
    self.ui.m_text3:setString(getLang("41576138", info.cur, info.max))      --41576138={0}/{1}

    --是否有密码
    self.ui.m_lockSp:setVisible(info.secret == "1")

    --房间模式
    self.ui.m_autoSp:setVisible(info.auto and info.auto == "1")

    self:refreshSelect()
end

function RoomListCell:refreshSelect()
    if self.info.selectCb then
        local beSelected = self.info.selectCb(self.info.id)
        self.ui.m_selectSp:setVisible(beSelected)
    end
end

function RoomListCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "msg.pubg.select")
end

function RoomListCell:onExit()
    unregisterScriptObserver(self, "msg.pubg.select")
end

function RoomListCell:onClickJoin()
    if atoi(self.info.cur) >= atoi(self.info.max) then
        LuaController:flyHint("", "", getLang("52034556"))
        return
    end

    if self.info.secret == "1" then
        local view = Drequire("game.Battlefield.room.RoomSetView").new(2, self.info.id)
        PopupViewController:addPopupView(view)
    else
        self.ctrl:joinRoom(self.info.id, "")
    end
end

return RoomListCell