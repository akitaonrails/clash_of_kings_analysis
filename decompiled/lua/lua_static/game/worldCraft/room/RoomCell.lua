local RoomCell = class("RoomCell", cc.TableViewCell)

local s_ccb_ui = 
{
    "game.worldCraft.room.RoomCell1_ui",
    "game.worldCraft.room.RoomCell2_ui",
}

local s_state_icon = 
{
    "craft_room_unready.png",
    "craft_room_ready.png",
}

local s_spine_ani = 
{
    "red",
    "blue",
}

function RoomCell:create(idx, info)
    local cell = RoomCell.new()
    local uiPath = s_ccb_ui[atoi(info.camp)]
    Drequire(uiPath):create(cell, 0)

    cell.ui.m_enterBtn:setSwallowsTouches(false)
    cell.ui.m_knockBtn:setSwallowsTouches(false)

    return cell
end

function RoomCell:ctor()
    self.ctrl = require("game.worldCraft.room.RoomController").getInstance()
end

function RoomCell:refreshCell(info, idx)
    self.info = info

    self.ui.m_spineNode:removeAllChildren()

    if info.uid then
        self.ui.m_node1:setVisible(true)
        self.ui.m_node2:setVisible(false)
        self.ui.m_nameText:setString(info.name)

        -- local phaseIcon = self.ctrl:getPhaseSmallIcon(info.phaseId)
        -- local phaseName = self.ctrl:getPhaseName(info.phaseId, info.star)
        -- self.ui.m_phaseText:setString(phaseName)

        -- local sf = CCLoadSprite:call("loadResource", phaseIcon)
        -- if sf then
        --     self.ui.m_phaseIcon:setSpriteFrame(sf)
        -- end

        local info_pic      = info.pic
        local info_picVer   = atoi(info.picVer)
        local info_uid      = info.uid
        local info_picfraId = info.picfraId or ""
        
        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 70)				
        self.ui.m_iconNode:removeAllChildren()
        self.ui.m_iconNode:addChild(headIcon)

        if atoi(info.owner) == 1 then
            self.ui.m_ownerSp:setVisible(true)
            self.ui.m_readySp:setVisible(false)
        else
            local iconPath = s_state_icon[atoi(info.state)]
            if iconPath then
                local sf = CCLoadSprite:call("loadResource", iconPath)
                self.ui.m_readySp:setSpriteFrame(sf)
                self.ui.m_readySp:setVisible(true)

                self:beReady()
            else
                self.ui.m_readySp:setVisible(false)
            end

            self.ui.m_ownerSp:setVisible(false)
        end

        self.ui.m_capStar:setVisible(info.captain == "1")

        local mineUid = PlayerInfoController:getUid()
        if info.isOwnerCb() and info_uid ~= mineUid then
            self.ui.m_knockBtn:setVisible(true)
        else
            self.ui.m_knockBtn:setVisible(false)
        end
    else
        self.ui.m_node1:setVisible(false)
        self.ui.m_node2:setVisible(true)
        self.ui.m_enterBtn:setEnabled(true)
    end
end

function RoomCell:beReady()
    local dpath = CCFileUtils:sharedFileUtils():getWritablePath()
    local rootPath = string.join("", dpath, "dresource/")

    local function addSpine(atlas, json, aniName, node)
        local skin_file = string.join("", rootPath, atlas) 
        local skin_json = string.join("", rootPath, json)
        if cc.FileUtils:getInstance():isFileExist(skin_file) 
            and cc.FileUtils:getInstance():isFileExist(skin_json) 
            then
            local spineObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if spineObj then
                spineObj:setAnimation(0, aniName, true)
                node:addChild(spineObj)
            end
        end
    end

    addSpine("sk_happyzb_ready.atlas", "sk_happyzb_ready.json", s_spine_ani[atoi(self.info.camp)], self.ui.m_spineNode)
end

function RoomCell:onClickEnter()
    self.ctrl:reqRoomPos(atoi(self.info.camp), atoi(self.info.pos))
    self.ui.m_enterBtn:setEnabled(false)
end

function RoomCell:onClickKnock()
    self.ctrl:reqRoomKnock(self.info.uid)
    self.ui.m_knockBtn:setEnabled(false)
end

return RoomCell