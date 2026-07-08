--亚特兰蒂斯boss 报名页面

local AtlantisBossRaidApplyCard = Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidApplyCard")
local AtlantisBossRaidApplyView = class("AtlantisBossRaidApplyView",
function()
    return PopupBaseView:create()
end
)

function AtlantisBossRaidApplyView:create(param)
    local view = AtlantisBossRaidApplyView.new()
    Drequire("game.AtlantisBossRaid.view.AtlantisBossRaidApplyView_ui"):create(view, 0)
    if view:initView(param) then
        return view
    end
end

function AtlantisBossRaidApplyView:initView(param)
    CCLoadSprite:call("loadDynamicResourceByName", "AtlantisBossRaid_face")
    self.ui.m_refbtnlabel:setString(getLang("52585098")) --52585098=刷新
    self.ctl = require("game.AtlantisBossRaid.AtlantisBossRaidController").getInstance()
    self:initTable()

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local plistPath = rootPath .. "skinparticle/lvhuo.plist"
	--local particle = ParticleController:call("createParticleForLua", plistPath)
	--if particle then
    --    -- particle:setCascadeOpacityEnabled(true)
    --    particle:setBlendFunc(cc.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_ALPHA))
    --    particle:setPositionX(320)
    --    particle:setPositionY(0)
	--	self.ui.m_bottomEffectNode:addChild(particle)
	--end
    
    local winSize = self:getContentSize()
    --self.ui.m_bg:setScaleY(  winSize.height / 1000 )

    local playerInfo = GlobalData:call("getPlayerInfo")
    local myAllianceId = playerInfo:call("getAllianceId")
    LogController:postEventLog("BI_OPEN_RAID_APPLY_VIEW",{allianceId=myAllianceId,dungeonLevel=self.ctl.dungeonLevel})
    return true
end

function AtlantisBossRaidApplyView:onEnter()
    self.enterView = true
    self.config = RaidSystem.getInstance():getConfigById(self.ctl.raidId)
    self:setTitleName( getLang(self.config.groupConfig.name) )
    -- self:setTitleName("$$等待盟主或R{0}以上成员开始战斗")
    -- if self.ctl.access == RAID_ACCESS.MEMBER or self.ctl.access == RAID_ACCESS.VIEWER then 
    --     self.ui.m_desLabel:setString(getLang("52585045", "R"..self.ctl.fightR))
    --     self.ui.m_startBtn:setVisible(false)
    -- else 
    --     self.ui.m_desLabel:setString(getLang("52585050", "R"..self.ctl.fightR))
    --     self.ui.m_startBtn:setVisible(true)
    --     CCCommonUtilsForLua:setButtonTitle(self.ui.m_startBtn, getLang("52585049"))
    -- end
    registerScriptObserver(self, self.updateView, "AtlantisBossRaid_UpdateJoinInfo")
    registerScriptObserver(self, self.needClosePanel, "atlantis_close_all_panel")
end

function AtlantisBossRaidApplyView:updateView()
    self.data = self.ctl.joinData
 
    self:sortPlayerInfo()
    self:updateCards()

    --报名的玩家数量
    local n = 0
    for _, v in pairs(self.players) do
        if v.name ~= nil then 
            n = n + 1 
        end
    end

    local tankN = 0;
    ----dump(self.playerTank)
    if self.playerTank ~= nil and #self.playerTank >0 and self.playerTank[1].name ~= nil then tankN = 1 end 
    -- ----dump(self.data)
    for _, v in pairs(self.data.positionLimit) do
        if tonumber(v.position) == RAID_ROLE.TANK then
            self.tankLimit = v.limit
            self.ui.m_playerTankNum:setString( tankN .."/"..v.limit )
        elseif tonumber(v.position) == RAID_ROLE.ORDINARY then 
            self.playerLimit = v.limit
            self.ui.m_playerNum:setString( n .."/"..v.limit )
        end
    end

    if self.selfJoin ~= true and self.enterView == true and self.ctl.curRaidState ~= RAID_STATE.FIGHT then 
        self.enterView = false
        self.ctl:startView()
    end

    dump(self.ctl.access)
    dump(self.ctl.curRaidState)
    dump(RAID_ACCESS.MEMBER)
 --[[
        非能开启战斗的领主显示规则如下
1.不显示开始战斗按钮，再该区域显示如下信息
   a.未选则位置时，显示“请选择你的位置（防御者或者攻击者）52585047
   b.选择好位置时，显示”等待盟主或R3以上玩家“开始战斗  58585046
   c.若玩家选好位置又取消，则返回a的显示
    ]]
    if tonumber( self.ctl.access ) == RAID_ACCESS.MEMBER or tonumber(self.ctl.access) == RAID_ACCESS.VIEWER then 
        if self.selfJoin then 
            self.ui.m_desLabel:setString(getLang("52585144", "R"..self.ctl.fightR))
        else
            self.ui.m_desLabel:setString(getLang("52585143"))
        end
        
        self.ui.m_startBtn:setVisible(false)
    else 
        dump("走到了这里")
        --[[
            能开启战斗的领主显示规则如下：
1.不显示开始战斗按钮，再该区域显示如下信息
   a.玩家未选择职业，显示文字“请选择你的位置（防御者或者攻击者）52585047
   b.玩家选择职业后，出现红色开始战斗按钮，
        ]]
        if self.selfJoin then 
            self.ui.m_desLabel:setString("")
            self.ui.m_startBtn:setVisible(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_startBtn, getLang("52585049"))
        else
            self.ui.m_desLabel:setString(getLang("52585143"))
            self.ui.m_startBtn:setVisible(false)
        end
    end

    if self.ctl.curRaidState == RAID_STATE.FIGHT then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_startBtn, getLang("52585049"))
        self.ui.m_startBtn:setVisible(true)
    end

end

function AtlantisBossRaidApplyView:sortPlayerInfo()
    self.players = {}
    self.playerTank = {}

    local uid = PlayerInfoController:getUid()
    self.selfJoin = false
    if self.data == nil then return end
    for _, v in pairs(self.data.players) do
        if v.uid == uid then self.selfJoin = true end
        if tonumber(v.position) == RAID_ROLE.TANK then 
            table.insert(self.playerTank, v)
            if v.uid == uid then self.selfIsT = true end
        else 
            table.insert(self.players, v)
            if v.uid == uid then self.selfIsT = false end
        end
    end

    table.sort(self.players, function(a, b)
        if a.uid == uid then return true end 
        if b.uid == uid then return false end 
        if atoi(a.allianceRank) == atoi(b.allianceRank) then 
            return atoi(a.power) > atoi(b.power)
        end
        return atoi(a.allianceRank) > atoi(b.allianceRank)
    end)
end

function AtlantisBossRaidApplyView:updateCards()
    self.ui.m_tankCon:removeAllChildren()
    local tank = AtlantisBossRaidApplyCard:create()
    self.ui.m_tankCon:addChild(tank)
    if #self.playerTank == 0 then 
        local d = {}
        d.type = "t"
        tank:refreshCell(d)
    else
        self.playerTank[1].type = "t"
        tank:refreshCell( self.playerTank[1])
    end
    -- tank:setRoleTagVisible(true)

    --根据副本最大参战人数上限，来判断，当前是否人员已经满了
    local maxmember = self.ctl:getMaxMember()
    local subNum = maxmember - #self.players

    ----dump( self.ctl.curRaidState )
    ----dump( RAID_STATE.FIGHT )

    if (false == self.selfJoin or (true == self.selfJoin and true == self.selfIsT)) and subNum >= 1 and self.ctl.curRaidState ~= RAID_STATE.FIGHT then 
        table.insert(self.players, 1, {})
        subNum = subNum - 1
    end

    -- ----dump( maxmember )
    -- ----dump( subNum )

    for index = 1, subNum do
        table.insert(self.players, {})
    end

    ----dump( self.players )
    self.m_tableView:reloadData()
end

function AtlantisBossRaidApplyView:onExit()
    if self.gotoBattle ~= true then --and self.selfJoin ~= true then 
        self.ctl:leaveView()
    end
    unregisterScriptObserver(self, "AtlantisBossRaid_UpdateJoinInfo")
    unregisterScriptObserver(self, "atlantis_close_all_panel")
end

function AtlantisBossRaidApplyView:initTable()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end


	-- local size = self.ui.m_list:getContentSize()
    local winSize = self:getContentSize()
    winSize.height = winSize.height-524
	-- local size = ccp(640, winSize.height-524)
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(winSize)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_list:addChild(self.m_tableView)
end

function AtlantisBossRaidApplyView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.players then return end

    local cell = tab:dequeueGrid()
    local itemData = self.players[luaIdx]

    if not cell then 
        cell = AtlantisBossRaidApplyCard:create()
    end

    ----dump(itemData)
    ----dump(idx)
    itemData.type = "a"
    cell:refreshCell(itemData, idx)
    -- cell:setRoleTagVisible(false)

	return cell
end

function AtlantisBossRaidApplyView:numberOfCellsInTableView()
    return math.ceil(#self.players / 3)
end

function AtlantisBossRaidApplyView:numberOfGridsInCell()
    return 3
end

function AtlantisBossRaidApplyView:gridSizeForTable()
    return 205, 300
end

function AtlantisBossRaidApplyView:onRefreshClick()
    local now = getWorldTime()
    if self.refreshTime and (now - self.refreshTime) < 10 then 
        LuaController:flyHint("", "", getLang("52585058") )
        return
    end
    self.refreshTime = now
    self:sortPlayerInfo()
    self:updateCards()
end

function AtlantisBossRaidApplyView:onStartClick()
    local n = 0
    for _, v in pairs(self.players) do
        if v.name ~= nil then 
            n = n + 1 
        end
    end

    local tankN = 0
    if self.playerTank and #self.playerTank>0 and self.playerTank[1].name ~= nil then tankN = 1 end 
    self.ctl:enterRaid(tankN, n, self.tankLimit, self.playerLimit)
end

function AtlantisBossRaidApplyView:needClosePanel()
    self:call("closeSelf")
end

return AtlantisBossRaidApplyView
