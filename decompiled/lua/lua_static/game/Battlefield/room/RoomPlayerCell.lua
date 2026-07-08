local RoomPlayerCell = class("RoomPlayerCell", cc.TableViewCell)

function RoomPlayerCell:create()
    local cell = RoomPlayerCell.new()
    Drequire("game.Battlefield.room.RoomPlayerCell_ui"):create(cell, 0)
    return cell
end

function RoomPlayerCell:ctor()
    self.ctl = require("game.Battlefield.room.RoomManager").getInstance()
end

function RoomPlayerCell:refreshCell(info, idx)
    self.info = info
    
    self.ui.m_knockBtn:setVisible(false)
    self.ui.m_phaseNode:setVisible(true)
    -- self.ui.m_phaseNode:removeAllChildren()
    self.ui.m_phaseIcon:setVisible(false)
    self.ui.m_headNode:removeAllChildren()
    self.ui.m_capStar:setVisible(false)
    self.ui.m_node1:setVisible(true)
    self.ui.m_text1:setColor(cc.c3b(236, 220, 170))
    self.ui.m_exchangeBtn:setVisible(false)
    self.ui.m_undoSp:setVisible(false)
    self.ui.m_statusNode:setVisible(false)

    local bg = "pubg_bg_6"
    if info.uid then
        local nameStr = ""
        if info.abbr ~= "" then
            nameStr = string.join("", "(", info.abbr, ")")
        end

        nameStr = string.join("", nameStr, info.name, "(#", info.kingdom, ")")
        self.ui.m_text1:setString(nameStr)

        if info.uid == PlayerInfoController:getUid() then
            self.ui.m_text1:setColor(cc.c3b(132, 233, 170))
        else
            self.ui.m_text1:setColor(cc.c3b(236, 220, 170))
        end
        
        local phaseIcon = self.ctl:getPhaseIcon(info.phaseId)
        local sf = CCLoadSprite:call("loadResource", phaseIcon .. ".png")
        if sf then
            self.ui.m_phaseIcon:setSpriteFrame(sf)
            self.ui.m_phaseIcon:setVisible(true)
        end
        
        local info_pic      = info.pic
        local info_picVer   = atoi(info.picVer)
        local info_uid      = info.uid
        local info_picfraId = info.picfraId or ""
        
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 75)				
        headIcon:removeChildByTag(666)
        
        self.ui.m_headNode:addChild(headIcon)

        if info.captain then
            self.ui.m_capStar:setVisible(true)
            bg = "pubg_bg_5"
        end

        if info.undo then
            self.ui.m_undoSp:setVisible(true)
        end

        if info.online ~= nil then
            self.ui.m_statusNode:setVisible(true)
            if info.online == "1" then
                self.ui.m_statusText:setColor(cc.c3b(132, 233, 170))
                self.ui.m_statusText:setString(getLang("52145751")) --52145751=在线
            else
                self.ui.m_statusText:setColor(cc.c3b(158, 158, 158))
                self.ui.m_statusText:setString(getLang("52145752")) --52145752=离线
            end
        end
    else
        bg = "pubg_bg_7"

        if not info.lock then
            self.ui.m_exchangeBtn:setVisible(true)
            self.ui.m_text1:setString(getLang("52098313"))  --52098313=等待加入
        end
    end

    if info.lock then
        self.ui.m_node1:setVisible(false)
        self.ui.m_lockSp:setVisible(true)
        self.ui.m_knockBtn:setVisible(false)
        self.ui.m_phaseNode:setVisible(false)
        self.ui.m_text1:setString(getLang("52098314"))
        self.ui.m_text1:setColor(cc.c3b(147, 147, 147))
    end

    local sf = CCLoadSprite:call("loadResource", bg .. ".png")
    if sf then
        self.ui.m_stateBg:setSpriteFrame(sf)
    end

    self:refreshSelect()
end

function RoomPlayerCell:refreshSelect()
    if self.info.selectCb then
        local beSelected = self.info.selectCb(self.info.id)
        self.ui.m_selectSp:setVisible(beSelected)
    end
end

function RoomPlayerCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "msg.pubg.select")
end

function RoomPlayerCell:onExit()
    unregisterScriptObserver(self, "msg.pubg.select")
end

function RoomPlayerCell:changeBtn()
    if not self.info.uid then return end
    local uid = PlayerInfoController:getUid()
    if uid == self.info.uid then return end

    if self.ui.m_knockBtn:isVisible() then
        self.ui.m_knockBtn:setVisible(false)
        self.ui.m_phaseNode:setVisible(true)
    else
        self.ui.m_knockBtn:setVisible(true)
        self.ui.m_phaseNode:setVisible(false)
    end
end

function RoomPlayerCell:onClickKnock()
    local function callback() self.ctl:knockPlayer(self.info.uid) end
    YesNoDialog:show(getLang("52098315", self.info.name), callback)
end

function RoomPlayerCell:onClickExchange()
    self.ctl:exchangeSolt(atoi(self.info.team), atoi(self.info.pos))
end

return RoomPlayerCell