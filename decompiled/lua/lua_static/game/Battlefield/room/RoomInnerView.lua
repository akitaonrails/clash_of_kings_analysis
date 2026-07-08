local RoomInnerView = class("RoomInnerView", PopupBaseView)
--每队最大五人
local s_team_max_players = 5

function RoomInnerView:ctor(roomData)
    CCLoadSprite:call('loadDynamicResourceByName', 'Battlefield_face')
    Drequire("game.Battlefield.room.RoomInnerView_ui"):create(self, 1)
    self.ctl = require("game.Battlefield.room.RoomManager").getInstance()
    -- dump(roomData.teams, "roomData.teams")
    --当前显示队伍
    self.page = 1
    --队伍数量
    self.teamCnt = table.getn(roomData.teams)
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
    self:analysisTeamData(roomData.teams)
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

function RoomInnerView:analysisTeamData(teams)
    for i = 1, self.teamCnt do
        self.teams[i] = {}
        for j = 1, s_team_max_players do
            table.insert(self.teams[i],
            {
                lock = (j > self.tMax),
                team = i - 1,
                pos = j - 1,
            })
        end
    end

    local uid = PlayerInfoController:getUid()
    for _, team in ipairs(teams) do
        for _, player in ipairs(team) do
            local team = atoi(player.team) + 1
            local pos = atoi(player.pos) + 1
            self.teams[team][pos] = player

            if player.uid == uid then
                self.page = team
            end

            --房主
            player.captain = player.uid == self.uid

            --取消者
            player.undo = player.uid == self.undoUid

            self.playerMap[player.uid] = player
        end
    end
end

function RoomInnerView:initView()
    self.ui.m_autoText:setVisible(self.autoMode)
    local roomStr = string.join("", getLang("52098312"), " : ", self.roomId)
    self.ui.m_roomText:setString(roomStr)
    
    --52098346=已自动将您分配至{0}队
    LuaController:flyHint("", "", getLang("52098346", self.page))

    self:createPageNode()
    self:refreshList()
    self:checkMatchAndStart()   
    self:refreshNum()
    self:refreshBottom()
    self:initChatList()
end

function RoomInnerView:initChatList()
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

function RoomInnerView:createPageNode()
    local num = self.teamCnt
    local offsetX = 30
    local startX = -(num - 1) * 0.5 * offsetX

    self.ui.m_pageNode:removeAllChildren()
    for i = 1, num do
        local sp = CCLoadSprite:call("createSprite", "Gold_02_gold_new.png")
        self.ui.m_pageNode:addChild(sp)
        sp:setPositionX(startX + offsetX * (i - 1))
        sp:setTag(i)
    end

    self.m_pageIcon = CCLoadSprite:call("createSprite", "Gold_01_gold_new.png")
    self.ui.m_pageNode:addChild(self.m_pageIcon)
end

function RoomInnerView:checkMatchAndStart()
    if not self.start then
        if getTimeStamp() < self.matchTime then
            self:showCountDown()
        else
            self:hideCountDown()
        end
    end

    if self.start then
        BattlefieldController.getInstance():reqAncestralTestEnter()
    end
end

function RoomInnerView:refreshNum()
    self.nowCount = sizen(self.playerMap)
    self.ui.m_numText:setString(getLang("52098329", self.nowCount, self.allCount))

    if self.nowCount < self.allCount then
        self.ui.m_warningText:setVisible(true)
    else
        self.ui.m_warningText:setVisible(false)
    end
end

function RoomInnerView:refreshBottom()
    if self.onwer then
        self.ui.m_bottomNode:setVisible(true)
    else
        self.ui.m_bottomNode:setVisible(false)
    end
end

function RoomInnerView:refreshList()
    local list = self.teams[self.page]
    self.ui:setTableViewDataSource("m_listView", list)
    self.ui.m_listView:setBounceable(false)
   
    self.ui.m_preBtn:setVisible(true)
    self.ui.m_nextBtn:setVisible(true)
    self.ui.m_teamText:setString(getLang("52098318", self.page, self.teamCnt))
    local dot = self.ui.m_pageNode:getChildByTag(self.page)
    if dot then
        local x, y = dot:getPosition()
        self.m_pageIcon:setPosition(x, y)
    end

    local format = "pubg_banner_%d.png"
    local path = string.format(format, self.page)
    local sf = CCLoadSprite:call("loadResource", path)
    if sf then
        self.ui.m_teamBg:setSpriteFrame(sf)
        self.ui.m_teamBg:setPreferredSize(cc.size(640, 40))
    end

    self.ui.m_teamText1:setString(getLang("52098410", self.page))

    local x = self.ui.m_teamText1:getPositionX()
    local size = self.ui.m_teamText1:getContentSize()
    self.ui.m_teamSp:setPositionX(x - size.width / 2 - 27)
end

function RoomInnerView:roomChange(param)
    local data = dictToLuaTable(param)

    local ownerChange = false
    if data.uid then
        local uid = PlayerInfoController:getUid()

        self.uid = data.uid
        self.onwer = (uid == self.uid)
        ownerChange = true

        local player = self.playerMap[data.uid]
        if player then
            player.captain = true
            LuaController:flyHint("", "", getLang("52098385", player.name))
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

            if atoi(player.team) + 1 == self.page then
                self:refreshList()
            end
        end

        self:showUndoToast()
    end

    if data.oUid and self.playerMap[data.oUid] then
        local player = self.playerMap[data.oUid]
        player.online = data.online

        local team = atoi(player.team) + 1
        if team == self.page then
            self:refreshList()
        end
    end

    if data.player then
        for _, player in ipairs(data.player) do
            local team = atoi(player.team) + 1
            local pos = atoi(player.pos) + 1
            local originTeam

            if self.playerMap[player.uid] then
                local originPlayer = self.playerMap[player.uid]
                if originPlayer.team ~= player.team or 
                    originPlayer.pos ~= player.pos then
                    originTeam = atoi(originPlayer.team) + 1
                    local originPos = atoi(originPlayer.pos) + 1
                    self.teams[originTeam][originPos] = 
                    {
                        lock = false,
                        team = originTeam - 1,
                        pos = originPos - 1,
                    }
                end
            end

            --房主
            if player.uid == self.uid then
                player.captain = true
            else
                player.captain = false
            end

            --取消的人
            if player.uid == self.undoUid then
                player.undo = true
            else
                player.undo = false
            end

            if team == 0 or pos == 0 then
                if self.playerMap[player.uid] then
                    local captain = self.playerMap[player.uid].captain
                    local playerName = self.playerMap[player.uid].name
                    if captain then
                        LuaController:flyHint("", "", getLang("52098384", playerName))
                    else
                        LuaController:flyHint("", "", getLang("52098386", playerName))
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
                    LuaController:flyHint("", "", getLang("52098387", player.name))
                end
                self.teams[team][pos] = newPlayer
                self.playerMap[player.uid] = newPlayer
            end

            --改变的再当前页刷新页面
            if team == self.page or originTeam == self.page 
                or ownerChange == true then
                self:refreshList()
            end
        end        
    end

    if data.start then self.start = (data.start == "1") end

    self:checkMatchAndStart()
    self:refreshNum()
end

function RoomInnerView:beKnocked()
    LuaController:flyHint("", "", getLang("52098325"))
    PopupViewController:call("goBackPopupView")
end

--游戏从后台切到前台 重新请求房间数据
function RoomInnerView:refreshRoom()
    self.ctl:reqRoomInfo()
    PopupViewController:call("goBackPopupView")
end

function RoomInnerView:onEnter()
    UIComponent:call("showPopupView", 12)
    registerScriptObserver(self, self.roomChange, "msg.pubg.roomChange")
    registerScriptObserver(self, self.refreshRoom, "app.enter.foreground")
end

function RoomInnerView:onExit()
    unregisterScriptObserver(self, "msg.pubg.roomChange")
    unregisterScriptObserver(self, "app.enter.foreground")
end

function RoomInnerView:tableCellTouched(tab, cell)
    if self.onwer and cell then cell:changeBtn() end
end

function RoomInnerView:showCountDown()
    self.ui.m_countdownNode:setVisible(true)

    local remain = math.ceil(self.matchTime - getTimeStamp())
    remain = remain > 9 and 9 or remain

    local format = "pubg_num_%d.png"
    local frameTable = {}
    for index = remain, 0, -1 do 
        local frame = CCLoadSprite:call("loadResource", string.format(format, index))
        if frame then
            table.insert(frameTable, frame)
        end
    end

    local frameAnimation = cc.Animation:createWithSpriteFrames(frameTable, 1)
	local frameAnimate = cc.Animate:create(frameAnimation)
    self.ui.m_numSp:stopAllActions()
    self.ui.m_numSp:runAction(frameAnimate)

    self.ui.m_bottomNode:setVisible(false)
end

function RoomInnerView:hideCountDown()
    self.ui.m_countdownNode:setVisible(false)
    self:refreshBottom()
end

function RoomInnerView:showUndoToast()
    local player = self.playerMap[self.undoUid]
    if player then
        local name = player.name
        local team = atoi(player.team) + 1

        LuaController:flyHint("", "", getLang("52098359", tostring(team), name))
    end
end

function RoomInnerView:onClickPre()
    self.page = self.page - 1
    if self.page < 1 then self.page = self.teamCnt end
    self:refreshList()
end

function RoomInnerView:onClickNext()
    self.page = self.page + 1
    if self.page > self.teamCnt then self.page = 1 end
    self:refreshList()
end

function RoomInnerView:onClickSet()
    if self.onwer then
        local view = Drequire("game.Battlefield.room.RoomSetView").new(3)
        PopupViewController:addPopupView(view)
    else
        LuaController:flyHint("", "", getLang("146002"))
    end
end

function RoomInnerView:onClickStart()
    if self.onwer then
        local function confirm() self.ctl:startMatch() end
        if self.nowCount < self.allCount then
            YesNoDialog:call("showYesNoFun", getLang("52145724"), nil, getLang("cancel_btn_label"), cc.CallFunc:create(confirm), 
            getLang("confirm"))
        else
            confirm()
        end
    else
        LuaController:flyHint("", "", getLang("146002"))
    end
end

function RoomInnerView:onClickCancel()
    self.ctl:cancelMatch()
end

function RoomInnerView:onClickReturn()
    local function callback() 
        self.ctl:leaveRoom() 
        PopupViewController:call("goBackPopupView")
    end
    YesNoDialog:show(getLang("52098316"), callback)
end

function RoomInnerView:onClickBtnInfo()
    FaqHelper:call("showSingleFAQ", "45320")
end

return RoomInnerView