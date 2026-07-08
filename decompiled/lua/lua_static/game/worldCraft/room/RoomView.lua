local RoomView = class("RoomView", PopupBaseView)

local s_member_cnt = 20

function RoomView:ctor(data)
    self.data = data
    
    self.team1 = {}
    self.team2 = {}
    self.playerMap = {}
   
    self.state = 0
    self.owner = false
    self.numOk = true
    self.readyOk = true

    self.num1 = 0
    self.num2 = 0
    
    self.ctrl = require("game.worldCraft.room.RoomController").getInstance()
    Drequire("game.worldCraft.room.RoomView_ui"):create(self, 1)
    self:initSpine()
    self:refreshView()
end

function RoomView:refreshView()
    self:generatePlayer()
    
    self:refreshOnwer()
    self:refreshReady()
    self:refreshStart()
    self:refreshPhase()
    self:refreshNum()

    self.ui.m_listView1._saveOriginOffset = true
    self.ui.m_listView2._saveOriginOffset = true
    
    self.ui.m_idText:setString(self.data.id)
    self.ui:setTableViewDataSource('m_listView1', self.team1)
    self.ui:setTableViewDataSource('m_listView2', self.team2)
end

function RoomView:initSpine()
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

    addSpine("sk_happyzb_room.atlas", "sk_happyzb_room.json", "animation", self.ui.m_spineNode)
end

function RoomView:generatePlayer()
    for index = 1, s_member_cnt do
        self.team1[index] = {
                                camp = 1,
                                pos = index - 1,
                            }
    end 

    for index = 1, s_member_cnt do
        self.team2[index] = {
                                camp = 2,
                                pos = index - 1,
                            }
    end 

    self.num1 = 0
    self.num2 = 0
    self.playerMap = {}
    self.readyOk = true
    
    local count = 0
    local mineUid = PlayerInfoController:getUid()

    local function isOwnerMine() return self.owner end

    for _, member in ipairs(self.data.member or {}) do
        local tPos = atoi(member.pos) + 1

        if tPos > 0 then
            member.isOwnerCb = isOwnerMine

            self.playerMap[member.uid] = member

            if atoi(member.camp) == 1 then
                self.team1[tPos] = member
                self.num1 = self.num1 + 1
            else
                self.team2[tPos] = member
                self.num2 = self.num2 + 1
            end

            if member.uid == mineUid then
                self.owner = (member.owner == "1")
                self.state = atoi(member.state)
            end

            if atoi(member.state) ~= 1 and 
                    atoi(member.owner) ~= 1 then
                self.readyOk = false
            end

            count = count + 1
        else
            if member.uid == mineUid then self:beKnocked() end
        end
    end

    self.numOk = (count >= atoi(self.data.startCnt))
end

function RoomView:beKnocked()
    LuaController:flyHint("", "", getLang("52034566"))
    PopupViewController:call("goBackPopupView")
end

function RoomView:refreshOnwer()
    if self.owner then
        self.ui.m_setBtn:setVisible(true)
        self.ui.m_startBtn:setVisible(true)
        self.ui.m_readyBtn:setVisible(false)
        self.ui.m_enterBtn:setVisible(false)
    else
        self.ui.m_setBtn:setVisible(false)
        self.ui.m_startBtn:setVisible(false)
        self.ui.m_readyBtn:setVisible(true)
        self.ui.m_enterBtn:setVisible(false)
    end

    if self.data.build == "1" then
        self.ui.m_startBtn:setVisible(false)
        self.ui.m_readyBtn:setVisible(false)
        self.ui.m_enterBtn:setVisible(true)
    end
end

function RoomView:refreshReady()
    if not self.owner and not (self.data.build == "1") then
        if self.state == 0 then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_readyBtn, getLang("138658"))
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_readyBtn, getLang("138657"))
        end
    end
end

function RoomView:refreshStart()
    -- if self.owner and not (self.data.build == "1") then
    --     if self.num1 > 0 and self.num2 > 0 
    --         and self.num1 + self.num2 > atoi(self.data.startCnt) then
    --         self.ui.m_startBtn:setEnaled(true)
    --     else
    --         self.ui.m_startBtn:setEnaled(false)
    --     end
    -- end
end

function RoomView:refreshPhase()

end

function RoomView:refreshNum()
    self.ui.m_num1:setString(getLang("101284", self.num1, self.data.allCnt))
    self.ui.m_num2:setString(getLang("101284", self.num2, self.data.allCnt))
end

function RoomView:roomChange(params)
    local data = dictToLuaTable(params)

    if data.build then
        self.data.build = (data.build == "1")
    end

    if data.phaseId then
        self.data.phaseId = data.phaseId
    end

    if data.key then
        self.data.key = data.key
    end

    if data.old then
        for _, member in ipairs(data.old) do
            if self.playerMap[member.uid] then
                if member.captain then
                    self.playerMap[member.uid].captain = member.captain
                end

                if member.owner then
                    self.playerMap[member.uid].owner = member.owner
                end

                if member.camp then
                    self.playerMap[member.uid].camp = member.camp
                end

                if member.pos then
                    self.playerMap[member.uid].pos = member.pos
                end

                if member.state then
                    self.playerMap[member.uid].state = member.state
                end
            end
        end
    end

    if data.new then
        for _, member in ipairs(data.new) do
            if not self.playerMap[member.uid] then
                table.insert(self.data.member, member)
            end
        end
    end

    self:refreshView()
end

function RoomView:onEnter()
    UIComponent:call("showPopupView", 12)
    registerScriptObserver(self, self.roomChange, "msg.craft.room")
end

function RoomView:onExit()
    self.ctrl:reqRoomLeave() 
    unregisterScriptObserver(self, "msg.craft.room")
end

function RoomView:onClickStart()
    if not self.numOk then
        LuaController:flyHint("", "", getLang("52034549"))
        return
    end
    
    if self.readyOk then
        GameController:call("showWaitInterface1", self.ui.m_startBtn)
        self.ctrl:reqRoomStart()
    else
        LuaController:flyHint("", "", getLang("52034565"))
    end
end

function RoomView:onClickShare()
    
end

function RoomView:onClickSet()
    local pSlots = splitString(self.data.key, ";")
    local params = {}
    params.phase1 = pSlots[1]
    params.phase2 = pSlots[2]
    params.key = self.data.key
    params.access = (params.key ~= "")

    local view = Drequire("game.worldCraft.room.RoomSetView").new(params)
    PopupViewController:addPopupView(view)
end

function RoomView:confirmLeave()
    local function callback() 
        PopupViewController:call("goBackPopupView")
    end
    YesNoDialog:show(getLang("52034564"), callback)
end

function RoomView:onClickReady()
    local newState = (self.state == 0) and 1 or 0
    self.ctrl:reqRoomReady(newState)
end

function RoomView:onClickEnter()
    self.ctrl:reqRoomBattle()
end

function RoomView:onClickLeave()
    self:confirmLeave()
end

function RoomView:onClickReturn()
    self:confirmLeave()
end

function RoomView:onClickTip()
    FaqHelper:call("showSingleFAQ", "45314")
end

return RoomView 