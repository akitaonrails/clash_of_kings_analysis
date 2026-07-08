local RoomInner2View = class("RoomInner2View", PopupBaseView)
--每队最大五人
local s_team_max_players = 5

function RoomInner2View:ctor(roomData)
    CCLoadSprite:call('loadDynamicResourceByName', 'Battlefield_face')

    Drequire("game.Battlefield.room.RoomInnerView_ui"):create(self, 1)
    self.ctl = require("game.Battlefield.room.RoomManager").getInstance()
    --当前显示队伍
    self.page = 1
    --队伍数量
    self.teamCnt = 1
    --每队最大人数
    self.tMax = atoi(roomData.tMax)
    --隐藏未开启的位置
    s_team_max_players = self.tMax
    --当前人数
    self.nowCount = 1
    --总人数
    self.allCount = self.teamCnt * self.tMax
    --房主uid
    self.uid = roomData.uid
    --上一次取消准备玩家uid
    self.undoUid = roomData.undoUid
    --队伍数据
    self.teams = {}
    --uid对应玩家
    self.playerMap = {}
    self:analysisTeamData(roomData)
    --房间密码
    self.key = roomData.key
    --房间id
    self.roomId = roomData.id
    --是否能进入
    self.start = (roomData.start == "1")
    --匹配倒计时
    self.matchTime = atoi(roomData.matchTime) / 1000
    --是否是房主
    local uid = PlayerInfoController:getUid()
    self.onwer = (uid == self.uid)
    --房间模式
    self.autoMode = (roomData.auto == "1")
    -- self.matchTime = getTimeStamp() + 10
    --对话历史
    self.chatList = roomData.list or {}
    --对话cd
    self.chatCd = atoi(roomData.chatCd)
    --对话过了多久不显示
    self.showCd = atoi(roomData.showCd)
    --上次对话时间
    self.chatLastTime = 0
    self:initView()
end

function RoomInner2View:analysisTeamData(roomData)
    for j = 1, s_team_max_players do
        table.insert(self.teams,
        {
            lock = (j > self.tMax),
            pos = j - 1,
        })
    end
    
    local uid = PlayerInfoController:getUid()
    for _, player in ipairs(roomData.players) do
        local pos = atoi(player.pos) + 1
        self.teams[pos] = player

        --房主
        player.captain = player.uid == self.uid

        --取消者
        player.undo = player.uid == self.undoUid

        self.playerMap[player.uid] = player
    end
end

function RoomInner2View:initView()
    self.ui.m_autoText:setVisible(self.autoMode)
    self:refreshList()
    self:refreshNum()
    self:refreshBottom()
    self:initChatList()
end

function RoomInner2View:initChatList()
    local xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_words")
    local rule = 
    {
        mgr = self.ctl,
        chatCd = self.chatCd,
        showCd = self.showCd,
        notifyKey = "msg.pubg.roomChange",
    }

    local msgMap = {}
    for msgId, msg in ipairs4ScatteredT(xmlData) do
        if msg.battle == "0" then
            msgMap[msgId] = msg
        end
    end

    self.simpleChatLayer = Drequire("game.CommonPopup.SimpleChatLayer").new(msgMap, self.chatList, self.playerMap, rule)
    self.ui.m_simpleChatNode:addChild(self.simpleChatLayer)
end

function RoomInner2View:checkMatchAndStart()
    if self.start then
        BattlefieldController.getInstance():reqAncestralTestEnter()
    else
        if self.matchTime > 0 then
            self:showCountDown()
        else
            self:hideCountDown()
        end
    end
end

function RoomInner2View:refreshNum()
    self.nowCount = sizen(self.playerMap)

    self.ui.m_warningText:setVisible(false)
end

function RoomInner2View:refreshBottom()
    if self.onwer then
        self.ui.m_bottomNode:setVisible(true)
    else
        self.ui.m_bottomNode:setVisible(false)
    end
end

function RoomInner2View:refreshList()
    self.ui.m_preBtn:setVisible(false)
    self.ui.m_nextBtn:setVisible(false)
    self.ui.m_teamText:setVisible(false)

    self.ui:setTableViewDataSource("m_listView", self.teams)
    self.ui.m_listView:setBounceable(false)

    local format = "pubg_banner_%d.png"
    local path = string.format(format, self.page)
    local sf = CCLoadSprite:call("loadResource", path)
    if sf then
        self.ui.m_teamBg:setSpriteFrame(sf)
        self.ui.m_teamBg:setPreferredSize(cc.size(640, 40))
    end

    for _, value in ipairs(self.teams) do
        local var = string.join("", getLang("52098312"), " : ", value.team)
        self.ui.m_teamText1:setString(var)
        break
    end

    local x = self.ui.m_teamText1:getPositionX()
    local size = self.ui.m_teamText1:getContentSize()
    self.ui.m_teamSp:setPositionX(x - size.width / 2 - 27)
end

function RoomInner2View:roomChange(param)
    local data = dictToLuaTable(param)

    if data.uid then
        local uid = PlayerInfoController:getUid()

        self.uid = data.uid
        self.onwer = (uid == self.uid)

        local player = self.playerMap[data.uid]
        if player then
            player.captain = true
            LuaController:flyHint("", "", getLang("52098385", player.name)) --52098385={0}成为了房主
        end
    end

   self:refreshBottom()

    if data.matchTime then
        self.matchTime = atoi(data.matchTime) / 1000
    end

    if data.key then self.key = data.key end

    if data.undoUid then
        self.undoUid = data.undoUid

        for uid, player in pairs(self.playerMap) do
            player.undo = false
        end

        local player = self.playerMap[self.undoUid]
        if player then 
            player.undo = true 

            self:refreshList()
        end

        self:showUndoToast()
    end

    if data.oUid and self.playerMap[data.oUid] then
        local player = self.playerMap[data.oUid]
        player.online = data.online
        self:refreshList()
    end

    if data.player then
        for _, player in ipairs(data.player) do
            local team = atoi(player.team) + 1
            local pos = atoi(player.pos) + 1

            if self.playerMap[player.uid] then
                local originPlayer = self.playerMap[player.uid]
                if originPlayer.team ~= player.team or originPlayer.pos ~= player.pos then
                    local originPos = atoi(originPlayer.pos) + 1
                    self.teams[originPos] = 
                    {
                        lock = false,
                        pos = originPos - 1,
                    }
                end
            end

            --房主
            player.captain = player.uid == self.uid

            --取消的人
            player.undo = player.uid == self.undoUid

            if team == 0 or pos == 0 then
                if self.playerMap[player.uid] then
                    local captain = self.playerMap[player.uid].captain
                    local playerName = self.playerMap[player.uid].name
                    if captain then
                        LuaController:flyHint("", "", getLang("52098384", playerName))  --52098384=房主{0}离开了房间
                    else
                        LuaController:flyHint("", "", getLang("52098386", playerName))  --52098386={0}离开了房间
                    end
                end

                self.playerMap[player.uid] = nil

                local uid = PlayerInfoController:getUid()
                if uid == player.uid then
                    self:beKnocked()
                    return
                end
            else
                local newPlayer = self.playerMap[player.uid]
                if newPlayer then
                    newPlayer.team = player.team
                    newPlayer.pos = player.pos
                else
                    newPlayer = player
                    LuaController:flyHint("", "", getLang("52098387", player.name)) --52098387={0}进入了房间
                end
                self.teams[pos] = newPlayer
                self.playerMap[player.uid] = newPlayer
            end

            --改变的再当前页刷新页面
            self:refreshList()
        end        
    end

    if data.start then 
        self.start = (data.start == "1") 
    end

    self:checkMatchAndStart()
    self:refreshNum()
end

function RoomInner2View:beKnocked()
    LuaController:flyHint("", "", getLang("52098325"))  --52098325=已被从房间内踢出
    PopupViewController:call("goBackPopupView")
end

--游戏从后台切到前台 重新请求房间数据
function RoomInner2View:refreshRoom()
    self.ctl:reqRoomInfo()
    PopupViewController:call("goBackPopupView")
end

function RoomInner2View:onEnter()
    UIComponent:call("showPopupView", 12)
    registerScriptObserver(self, self.roomChange, "msg.pubg.roomChange")
    registerScriptObserver(self, self.refreshRoom, "app.enter.foreground")
    self:checkMatchAndStart()   
end

function RoomInner2View:onExit()
    unregisterScriptObserver(self, "msg.pubg.roomChange")
    unregisterScriptObserver(self, "app.enter.foreground")
end

function RoomInner2View:tableCellTouched(tab, cell)
    if self.onwer and cell then cell:changeBtn() end
end

function RoomInner2View:showCountDown()
    if self.waitView == nil then
        self.waitView = Drequire("game.Battlefield.room.RoomWaitView").new()
        PopupViewController:addPopupView(self.waitView)
    end
end

function RoomInner2View:hideCountDown()
    if self.waitView then
        self.waitView:closeSelf()
        self.waitView = nil
    end
    self:refreshBottom()
end

function RoomInner2View:showUndoToast()
    local player = self.playerMap[self.undoUid]
    if player then
        local name = player.name
        local team = atoi(player.team) + 1

        LuaController:flyHint("", "", getLang("52098359", tostring(team), name))
    end
end

function RoomInner2View:onClickSet()
    if self.onwer then
        local view = Drequire("game.Battlefield.room.RoomSetView").new(3)
        PopupViewController:addPopupView(view)
    else
        LuaController:flyHint("", "", getLang("146002"))
    end
end

function RoomInner2View:onClickStart()
    if self.onwer then
        local function confirm() 
            self.ctl:startMatch() 
        end
        if self.nowCount < self.allCount then
            YesNoDialog:call("showYesNoFun", getLang("52145724"), nil, getLang("cancel_btn_label"), cc.CallFunc:create(confirm), getLang("confirm"))
        else
            confirm()
        end
    else
        LuaController:flyHint("", "", getLang("146002"))    --146002=权限不足
    end
end

function RoomInner2View:onClickCancel()
    self.ctl:cancelMatch()
end

function RoomInner2View:onClickReturn()
    local function callback() 
        self.ctl:leaveRoom() 
        PopupViewController:call("goBackPopupView")
    end
    YesNoDialog:show(getLang("52098316"), callback)
end

function RoomInner2View:onClickBtnInfo()
    FaqHelper:call("showSingleFAQ", "45320")
end

return RoomInner2View