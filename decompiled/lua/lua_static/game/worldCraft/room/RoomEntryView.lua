local RoomEntryView = class("RoomEntryView", PopupBaseView)

function RoomEntryView:ctor()
    self.ctrl = require("game.worldCraft.room.RoomController").getInstance()
    Drequire("game.worldCraft.room.RoomEntryView_ui"):create(self, 1)
    self:initView()
end

function RoomEntryView:initView()
    self.ctrl:reqRoomBase()
    self:refreshView()
    self:initSpine()
end

function RoomEntryView:refreshView(params)
    local data 
    data = {
        star = "5",
        win = 99,
        all = 100,
        winStreak = 99,
        phaseId = "52034608",
    }

    local function playAni(star)
        local scaleTo = cc.ScaleTo:create(0.2, 1)
        star:setScale(1.8)
        star:stopAllActions()
        star:runAction(scaleTo)
        star:setVisible(true)
    end

    -- for index = 1, atoi(data.star) do
    --     local starIdx = string.join("", "m_star", index)
    --     if self.ui[starIdx] then
    --         playAni(self.ui[starIdx])
    --     end
    -- end

    self.ui.m_text1:setString(data.win)
    self.ui.m_text2:setString(data.all)
    self.ui.m_text3:setString(data.winStreak)

    local phaseName = self.ctrl:getPhaseName(data.phaseId, data.star)
    self.ui.m_phaseText:setString(phaseName)

    local icon = self.ctrl:getPhaseIcon(data.phaseId)
    local sf = CCLoadSprite:call("loadResource", icon)
    if sf then 
        self.ui.m_phaseIcon:setSpriteFrame(sf)
        playAni(self.ui.m_phaseIcon)
    end
end

function RoomEntryView:initSpine()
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

    addSpine("sk_happyzb_ring.atlas", "sk_happyzb_ring.json", "animation", self.ui.m_spineNode1)
    addSpine("sk_happyzb_king.atlas", "sk_happyzb_king.json", "2loop", self.ui.m_spineNode2)
end

function RoomEntryView:onEnter()
    registerScriptObserver(self, self.refreshView, "msg.craft.roomBase")
end

function RoomEntryView:onExit()
    unregisterScriptObserver(self, "msg.craft.roomBase")
end

function RoomEntryView:onClickRank()
    local view = Drequire("game.worldCraft.room.RankView").new()
    PopupViewController:addPopupInView(view)
end

function RoomEntryView:onClickRoom()
    local view = Drequire("game.worldCraft.room.RoomListView").new()
    PopupViewController:addPopupInView(view)
end

function RoomEntryView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45314")
end

return RoomEntryView