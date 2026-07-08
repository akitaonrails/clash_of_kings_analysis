--@author: mm
--@date: 2016-12-09

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local cc = cc
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local CCLoadSprite = CCLoadSprite
-- local isTouchInside = isTouchInside
-- local CCCommonUtilsForLua = CCCommonUtilsForLua
-- local CC_ITOA = CC_ITOA
-- local CC_SECTOA = CC_SECTOA
--local gc = GlobalData:call("shared")
--local package = package

local prlc_path = "game.rank.PlayerRankListCell"
-- package.loaded[prlc_path] = nil
local PlayerRankListCell = Drequire(prlc_path)

local prl_cmd_path = "game.command.PlayerRankListCommand"
local pkrl_cmd_path = "game.command.PlayerKillRankListCommand"
local pbrl_cmd_path = "game.command.PlayerBuildingRankListCommand"
local plrl_cmd_path = "game.command.PlayerLevelRankListCommand"
local arl_cmd_path = "game.command.ArmedRankListCommand"
local gfrl_cmd_path = "game.command.GetFlowerRankListCommand"
local gfh_cmd_path = "game.command.GetFlowerHideNameCommand"
local erl_cmd_path = "game.command.EggRankListCmd"
local qst_cmd_path = "game.command.QuestionRankCmd"
local trsf_cmd_path = "game.command.TreasureFamRankCmd"
-- package.loaded[prl_cmd_path] = nil
-- package.loaded[pkrl_cmd_path] = nil
-- package.loaded[pbrl_cmd_path] = nil
-- package.loaded[plrl_cmd_path] = nil
-- package.loaded[arl_cmd_path] = nil
-- package.loaded[gfrl_cmd_path] = nil

--const
local TOP_HEIGHT_HD = 154
local PLAYER_RANK = "server.rank"
local GLOBAL_RANK = "global.rank"

--页签切换
-- RankState
RankState = 
{
    Local = 1, -- 本服
    Global = 2, -- 全服
}

--class
local PlayerRankListView = class("PlayerRankListView",
    function()
        return PopupBaseView:create()
    end
)


local HeroRecruitRankCtl = require("game.hero.NewUI_v2.HeroRecruitRankController").getInstance()

--fields
PlayerRankListView.m_infoList = nil -- CCSafeObject<CCNode> 
PlayerRankListView.m_buildBG = nil -- CCSafeObject<CCScale9Sprite> 
PlayerRankListView.m_rankTitle = nil -- CCSafeObject<CCLabelIF> 
PlayerRankListView.m_rankText = nil -- CCSafeObject<CCLabelIF> 
PlayerRankListView.m_textTitle1 = nil -- CCSafeObject<CCLabelIF> 
PlayerRankListView.m_textTitle2 = nil -- CCSafeObject<CCLabelIF> 
PlayerRankListView.m_timeLeftText = nil -- CCSafeObject<CCLabelIF> 
PlayerRankListView.m_totalNode = nil -- CCSafeObject<CCNode> 
PlayerRankListView.m_tabView = nil -- CCSafeObject<CCTableView> 
PlayerRankListView.m_type = 0 -- int 
PlayerRankListView.m_isgetAllCommand = false -- bool 
PlayerRankListView.m_data = nil --原为CCArray，现改用table，注意索引0和1！ -- CCSafeObject<CCArray> 
PlayerRankListView.m_allianceList = nil --std::vector<PlayerRankInfo*>，改用table。 -- vector<PlayerRankInfo*> 
PlayerRankListView.m_cityLv = 0 --int
PlayerRankListView.m_time = 0.0 -- double 
PlayerRankListView.m_waiteNode = nil -- CCNode* 
PlayerRankListView.m_waitInterface = nil -- WaitInterface*
PlayerRankListView.m_entry_onUpdateTime = -1 --循环函数的指针

--functions
function PlayerRankListView:create(type) --view|int
    local view = PlayerRankListView.new()
    if view:initView(type) == false then
        return nil
    end
    return view
end

function PlayerRankListView:initView(type)
    if type == nil then
        return false
    end

    if self:init(true) == false then
        Dprint("PlayerRankListView init error")
        return false
    end

    self.m_type = type

    self:setIsHDPanel(true)
    CCLoadSprite:call("doResourceByCommonIndex", 3, true)
    CCLoadSprite:call("doResourceByCommonIndex", 510, true)

    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "PlayerRank_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("PlayerRankListView loadccb error")
        return false
    else
        Dprint("PlayerRankListView loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)

    self:setContentSize(nodeccb:getContentSize())
    local extH = self:getExtendHeight()
    
    self.m_data = {}
    self.m_isgetAllCommand = false
    local oldBgHeight = self.m_buildBG:getContentSize().height
    self:changeBGHeight(self.m_buildBG)
    local newBgHeight = self.m_buildBG:getContentSize().height
    local addHeight = newBgHeight - oldBgHeight
    local winSize = cc.Director:sharedDirector():getIFWinSize()
    if CCCommonUtilsForLua:isIosAndroidPad() then
        addHeight = (winSize.height - 2048) / 2.4
        newBgHeight = winSize.height - TOP_HEIGHT_HD
        newBgHeight = newBgHeight / 2.4
    end

    self.m_nowPageIndex = RankState.Global
    self.m_nodePhase:setVisible(false) -- 周期切换node默认隐藏
    if CCCommonUtilsForLua:isFunOpenByKey("flowers_all_sev") and self.m_type==7 then
        self.node_changePage:setVisible(true)
        self.node_content:setPositionY(-90 )
        --默认全服
        CCCommonUtilsForLua:setButtonTitle(self.m_rankBtn1, getLang("140476"))
        CCCommonUtilsForLua:setButtonTitle(self.m_rankBtn2, getLang("140477"))
        self.btn_Hide:setVisible(true)
        self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height - 85))
    -- elseif self.m_type == 11 then -- 宝藏秘境
    --     self.node_changePage:setVisible(true)
    --     self.node_content:setPositionY(-90)
    --     CCCommonUtilsForLua:setButtonTitle(self.m_rankBtn1, getLang("140476"))
    --     CCCommonUtilsForLua:setButtonTitle(self.m_rankBtn2, getLang("140477"))
    --     self.btn_Hide:setVisible(true)
    --     self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height - 85))
    elseif self.m_type == 11 then
        self.node_changePage:setVisible(true)
        self.node_content:setPositionY(-90 )
        --默认全服
        CCCommonUtilsForLua:setButtonTitle(self.m_rankBtn1, getLang("4512039"))
        CCCommonUtilsForLua:setButtonTitle(self.m_rankBtn2, getLang("4512040"))
        self.btn_Hide:setVisible(true)
        self.m_infoList:setContentSize(cc.size(self.m_infoList:getContentSize().width, self.m_infoList:getContentSize().height - 85))
    else
        self.node_changePage:setVisible(false)
        self.node_content:setPositionY(0 )
        self.btn_Hide:setVisible(false)
        -- 可以切换周期的排行榜
        if self.m_type == 13 then
            self.m_nodePhase:setVisible(true)
            self.m_maxPhaseIndex = HeroRecruitRankCtl.m_phase - 1
            self.m_phaseIndex = self.m_maxPhaseIndex  -- 当前周期
            self.m_rankTitle:setVisible(false)
            self.m_rankText:setVisible(false)
            self.m_timeLeftText:setVisible(false)
            self.m_tipBtn:setVisible(false)
        end
    end

    local oldWidth = self.m_infoList:getContentSize().width
    local oldHeight = self.m_infoList:getContentSize().height
    self.m_infoList:setPositionY(self.m_infoList:getPositionY()-addHeight)
    self.m_infoList:setContentSize(cc.size(oldWidth, oldHeight+addHeight))
    
    local BGcount = (newBgHeight-80)/100+1-1
    for i = 0, BGcount - 1, 1 do
        local pic = CCLoadSprite:call("createSprite", "technology_09.png")
        self.m_totalNode:addChild(pic)
        pic:setPositionY(219-(i+1)*100)
    end
    self.m_textTitle1:setString(_lang("115825"))
   
    self.m_time = 0

    self.m_rankTitle:setString(_lang_1("108104",""))

    self.m_tabView = cc.TableView:create(self.m_infoList:getContentSize())
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tabView:setTouchPriority(TouchPriority.Touch_Default)
    self.m_infoList:addChild(self.m_tabView)
    
    self.m_waiteNode = cc.Node:create()
    self.m_waiteNode:setContentSize(winSize)
    self.m_waiteNode:setPosition(cc.p(0, -extH))
    self:addChild(self.m_waiteNode)
    self.m_waitInterface = nil

    self:getRankData()

    registerNodeEventHandler(self)
    registerTableViewHandler(self, self.m_tabView)

    --本来下方在onenter里面，似乎有问题。
    local name =""
    local title2 = ""
    if(self.m_type==1) then
        name =_lang("108101") .. " " ..  _lang("108103")
        title2 = _lang("102163")
    elseif(self.m_type==2) then
        name =_lang("108101") .. " " ..  _lang("108108")
        title2 = _lang("108109")
    elseif(self.m_type==3) then
        name =_lang("108101") .. " " ..  _lang("108110")
        title2 = _lang("108634")
    elseif(self.m_type==4) then
        name =_lang("108101") .. " " ..  _lang("108112")
        title2 = _lang("108634")
    elseif(self.m_type==5) then
        name =_lang("108101") .. " " ..  _lang("171028")
        title2 = _lang("171032")
    elseif(self.m_type==6) then
        name =_lang("171034")
        title2 =_lang_1("171015", "")
    elseif(self.m_type==7) then
        name =_lang("164260")
        title2 =_lang("164284")
    elseif(self.m_type==10) then
        name = _lang("4510070")
        title2 = _lang("160672")
    elseif(self.m_type==11) then 
        name = _lang("4512041")
        title2 = _lang("4512037")
    elseif (self.m_type==12) then
        name = _lang("4512041")
        title2 = _lang("115386")
    elseif (self.m_type==13) then
        name = _lang("660017")
        title2 = _lang("182091")
        self.m_rankPhaseMyRank:setString(_lang_1("108104","0"))
    elseif (self.m_type == 14) then
        name =_lang("108101") .. " " ..  _lang("108110")
        title2 = _lang("108634")
    end

    self.m_textTitle2:setString(title2)
    local left = 310 - 190
    local righthalf = self.m_textTitle2:getContentSize().width * self.m_textTitle2:getScaleX() * 0.5 --getOriginScaleX
    if (righthalf > left) then
        self.m_textTitle2:setPositionX(310 - righthalf)
    end
    self:setTitleName(name)
    return true
end

function PlayerRankListView:onEnter()
    -- CCNode:onEnter()
    if CCCommonUtilsForLua:isFunOpenByKey("flowers_all_sev") and self.m_type==7 then      
        registerScriptObserver(self, PlayerRankListView.refreashGlobalData, GLOBAL_RANK)
    end
    registerScriptObserver(self, PlayerRankListView.refreashData, PLAYER_RANK)
    --鲜花排行榜隐藏姓名
    registerScriptObserver(self, PlayerRankListView.changeHideName, "flower_hideking")
    registerScriptObserver(self, PlayerRankListView.goldEggRank, "MSG_GET_EGG_RANK_LIST")
end

function PlayerRankListView:onExit()
    if (self.m_waitInterface ~= nil) then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
    if CCCommonUtilsForLua:isFunOpenByKey("flowers_all_sev") and self.m_type==7 then
        unregisterScriptObserver(self, GLOBAL_RANK)
    end
    unregisterScriptObserver(self, PLAYER_RANK)
    unregisterScriptObserver(self, "flower_hideking")
    unregisterScriptObserver(self, "MSG_GET_EGG_RANK_LIST")
end

function PlayerRankListView:getRankData()
    self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_waiteNode)
    self.m_waitInterface:setPosition(cc.p(self.m_waiteNode:getContentSize().width/2, self.m_waiteNode:getContentSize().height/2))
    local cmd = nil
    if(self.m_type==1) then
        local PlayerRankListCommand = Drequire(prl_cmd_path)
        cmd = PlayerRankListCommand.create()
    elseif(self.m_type==2) then
        local PlayerKillRankListCommand = Drequire(pkrl_cmd_path)
        cmd = PlayerKillRankListCommand.create()
    elseif(self.m_type==3) then
        local PlayerBuildingRankListCommand = Drequire(pbrl_cmd_path)
        cmd = PlayerBuildingRankListCommand.create()
    elseif(self.m_type==4) then
        local PlayerLevelRankListCommand = Drequire(plrl_cmd_path)
        cmd = PlayerLevelRankListCommand.create()
    elseif(self.m_type==5) then
        local ArmedRankListCommand = Drequire(arl_cmd_path)
        cmd = ArmedRankListCommand.create()
        cmd:putParam("type", CCInteger:create(0))
    elseif(self.m_type==6) then
        local ArmedRankListCommand = Drequire(arl_cmd_path)
        cmd = ArmedRankListCommand.create()
        cmd:putParam("type", CCInteger:create(1))
    elseif(self.m_type==7) then
        local GetFlowerRankListCommand = Drequire(gfrl_cmd_path)
        cmd = GetFlowerRankListCommand.create()
    elseif(self.m_type == 8 or self.m_type == 9) then
        local EggRankCmd = Drequire(erl_cmd_path)
        cmd = EggRankCmd:create(self.m_type)
    elseif(self.m_type == 10) then 
        cmd = Drequire(qst_cmd_path).create()
    elseif(self.m_type == 11) then 
        self:changePages(RankState.Local)
        cmd = Drequire(trsf_cmd_path).create(0)
    elseif(self.m_type == 12) then
        cmd = Drequire(trsf_cmd_path).create(1)
    elseif(self.m_type == 13) then -- 切换周期
        self:changePhase(self.m_phaseIndex)
    elseif(self.m_type == 14) then
        self.m_rankTitle:setVisible(false)
        self.m_tipBtn:setVisible(false)
        utils.requestServer('milestone.buildingRank', {}, nil, function(tbl)
            if (self.m_waitInterface ~= nil) then
                self.m_waitInterface:call("remove")
                self.m_waitInterface = nil
            end
            self.m_data = {}
            local rankList = tbl.rankList or {}
            for i = 1, #rankList, 1 do
                self.m_data[i] = rankList[i]
            end
            self.m_tabView:reloadData()
        end)
    end

    if cmd then
        cmd:send()
    end
end

function PlayerRankListView:updateInfo()
    local gc = GlobalData:call("shared")
    local rli = gc:getProperty("rankListInfo")
    local playerRank = rli:getProperty("playerRank")
    self.m_rankText:setString(playerRank)
    if (self.m_type==7 and playerRank > 5000) then
        self.m_rankText:setString("5000+")
    end
    if (self.m_type==5 or self.m_type==6) then
        if (playerRank <= 0) then
            self.m_rankText:setString(_lang("171172"))
        end
    end

    -- 可切换周期（招募之神）
    if self.m_type == 13 then
        local phaseDes = _lang_1("176354", tostring(HeroRecruitRankCtl.m_curPhase))
        local startDate = CCCommonUtilsForLua:call("timeStampToYMD", HeroRecruitRankCtl.m_phaseStartTime/1000)
        local endDate = CCCommonUtilsForLua:call("timeStampToYMD", HeroRecruitRankCtl.m_phaseEndTime/1000)
        self.m_rankPhaseDes:setString(phaseDes .. " " .. startDate .. "--" .. endDate)
        self.m_rankPhaseMyRank:setString(_lang_1("108104", tostring(playerRank)))
    end

    self.m_data = nil
    self.m_data = {}
    self.m_allianceList = rli:getProperty("playerRankList") --std::vector<PlayerRankInfo*>

    for i = 1, #self.m_allianceList, 1 do
        self.m_data[i] = self.m_allianceList[i]
    end
    if (self.m_type==11) then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local uid = playerInfo:getProperty("uid")
        for i = 1, #self.m_data, 1 do
            if tostring(self.m_data[i]:getProperty("uid")) == tostring(uid) then
                self.m_rankText:setString(i)
                break
            end
            if i == #self.m_data then
                self.m_rankText:setString(TreasureFamManager.m_rankMax .."+")
            end
        end
    end


    Dprint("PlayerRankListView:updateInfo() m_data.size=", #self.m_data)
    self.m_tabView:reloadData()
end

function PlayerRankListView:changePages( pageIndex )
    self.m_nowPageIndex = pageIndex
    if self.m_type == 11 then

        if pageIndex == RankState.Local then -- 本地
            self.m_rankBtn1:setEnabled(false)
            self.m_rankBtn2:setEnabled(true)
            self.btn_Hide:setVisible(false)
            local cmd = Drequire(trsf_cmd_path).create(0)
            cmd:send()
            self.m_textTitle2:setString(getLang("4512037"))
        elseif pageIndex == RankState.Global then -- 全服
            self.m_rankBtn1:setEnabled(true)
            self.m_rankBtn2:setEnabled(false)
            self.btn_Hide:setVisible(false)
            local cmd = Drequire(trsf_cmd_path).create(1)
            cmd:send()
            self.m_textTitle2:setString(getLang("115386"))
        end

        
    else
        if pageIndex == RankState.Local then -- 本地
            self.m_rankBtn1:setEnabled(false)
            self.m_rankBtn2:setEnabled(true)
            self.m_rankText:setString(self.m_playerRank)
            self.m_data = self.m_localData
            self.btn_Hide:setVisible(false)

        elseif pageIndex == RankState.Global then -- 全服
            self.m_rankBtn1:setEnabled(true)
            self.m_rankBtn2:setEnabled(false)
            self.m_rankText:setString(self.m_globalRank)
            self.m_data = self.m_globalData
            self.btn_Hide:setVisible(true)
        end
        self.m_tabView:reloadData()
    end
end

function PlayerRankListView:refreashGlobalData(obj) --void|ccobj*
    --取消转圈组件
    if (self.m_waitInterface ~= nil) then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end

    local gc = GlobalData:call("shared")
    local rli = gc:getProperty("rankListInfo")
    if rli:getProperty("isHideName") == true then
        self.m_isHide = true
    else
        self.m_isHide = false
    end

    if self.m_isHide then
        CCCommonUtilsForLua:setButtonTitle(self.btn_Hide, getLang("140495")) -- 140495=显示领主姓名
    else
        CCCommonUtilsForLua:setButtonTitle(self.btn_Hide, getLang("140478")) -- 140478=隐藏领主姓名
    end

    --排名
    self.m_playerRank = rli:getProperty("playerRank")
    if (self.m_type==7 and self.m_playerRank > 5000) then
        self.m_playerRank = "5000+"
    end
    if (self.m_type==10 and self.m_playerRank > 100) then
        self.m_playerRank = "100+"
    end
    if (self.m_type==5 or self.m_type==6) then
        if (playerRank <= 0) then
            self.m_playerRank = _lang("171172")
        end
    end

    self.m_globalRank = rli:getProperty("globalRank")
    if (self.m_type==7 and (self.m_globalRank > 5000 or self.m_globalRank < 0)) then
        self.m_globalRank = "5000+"
    end
    if (self.m_type==5 or self.m_type==6) then
        if (playerRank <= 0) then
            self.m_globalRank = _lang("171172")
        end
    end

    --列表
    self.m_localData = nil
    self.m_localData = {}
    self.m_localList = rli:getProperty("playerRankList") --std::vector<PlayerRankInfo*>
    for i = 1, #self.m_localList, 1 do
        self.m_localData[i] = self.m_localList[i]
    end
    
    self.m_globalData = nil
    self.m_globalData = {}
    self.m_globalList = rli:getProperty("globalRankList") --std::vector<PlayerRankInfo*>
    for i = 1, #self.m_globalList, 1 do
        self.m_globalData[i] = self.m_globalList[i]
    end

    if self.m_type == 7 then
        self:changePages(self.m_nowPageIndex)
    else
        self:changePages(RankState.Global)
    end
end

function PlayerRankListView:refreashData(obj) --void|ccobj*
    if (self.m_waitInterface ~= nil) then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end

    --这里obj目前一直nil，那么跟c保持一致，保留吧。
    Dprint("PlayerRankListView:refreashData type(obj)=", type(obj), ", obj=", obj)
    if obj then
        local timeStr = tolua.cast(obj, "CCString")
        if (timeStr) then
            self.m_time = timeStr:doubleValue()
            if (self.m_time > 0 ) then
                local function luafunc(dt)
                    self:onUpdateTime(dt)
                end
                self.m_entry_onUpdateTime = self:getScheduler():scheduleScriptFunc(luafunc, 1.0, false) --false=一直执行咯？
                self.m_rankTitle:setPositionY(322)
                self.m_rankText:setPositionY(322)
                self:onUpdateTime(0)
            end
        end
    end
    self:updateInfo()
end

function PlayerRankListView:onUpdateTime(dt) -- void|float
    local gc = GlobalData:call("shared")
    local lastTime = self.m_time - gc:call("getWorldTime")
    if (lastTime>0) then
        self.m_timeLeftText:setString(CC_SECTOA(lastTime))
    else 
        self.m_timeLeftText:setString("")
    end
end

-- 这个方法被cellSizeForTable替代！
-- function PlayerRankListView:tableCellSizeForIndex(table, idx) --cc.size|cctableview*,uint
--     if (idx >= #self.m_allianceList) then
--         return cc.p(0, 0)
--     end
--     return cc.size(625, 120)
-- end

function PlayerRankListView:cellSizeForTable(table)
    return 625, 120
end

function PlayerRankListView:tableCellAtIndex(table, idx) -- cell|
    if (idx >= #self.m_data) then
        return nil
    end
    
    local isHide = self.m_isHide
    if not self.btn_Hide:isVisible() then
        isHide = false
    end
    local cell = table:dequeueCell() --PlayerRankListCell
    if (idx < #self.m_data) then
        local info = self.m_data[idx + 1] --PlayerRankInfo*
        if(cell) then
            cell:setData(self.m_nowPageIndex ,isHide , info,idx,self.m_type , self.m_infoList)
        else
            cell = PlayerRankListCell:create( self.m_nowPageIndex ,isHide , info,idx,self.m_type,self.m_infoList)
        end
    end
    return cell
end

function PlayerRankListView:numberOfCellsInTableView(table)
    local num =math.ceil(#self.m_data / 1)
    -- Dprint("PlayerRankListView:numberOfCellsInTableView(table) num=", num)
    return num -- num/1 ?
end

function PlayerRankListView:onTipBtnClick(pSender, pCCControlEvent)
    local title = _lang("108101") .. " " .. _lang("108103")
    local strTips = _lang("684939")
    if (self.m_type==3) and not GlobalDataCtr.checkIsGreenServer() then
        strTips= _lang("80000517")
    elseif (self.m_type==5) then
        strTips= _lang("171123")
    elseif (self.m_type==11) then
        strTips = getLang("4512130", 5)
    end

    PopupViewController:call("addPopupView", TipsView:call("create", strTips))
end

--本服
function PlayerRankListView:onClickRankBtn1(pSender, pCCControlEvent)
    self:changePages(RankState.Local) 
end

--全服
function PlayerRankListView:onClickRankBtn2(pSender, pCCControlEvent)
    self:changePages(RankState.Global) 
end

function PlayerRankListView:onclickHide(  )
    local GetFlowerHideNameCommand = Drequire(gfh_cmd_path)
    cmd = GetFlowerHideNameCommand.create()
    if cmd then
        cmd:send()
    end
end

function PlayerRankListView:changeHideName( ref)
    local tbl = dictToLuaTable(ref)
    if tbl.myHide then
        if tbl.myHide == "0" then
            self.m_isHide = false
        elseif tbl.myHide == "1" then
            self.m_isHide = true
        end
    end

    local gc = GlobalData:call("shared")
    local rli = gc:getProperty("rankListInfo")
    rli:setProperty("isHideName", self.m_isHide)
    self:refreashGlobalData(nil)
end

function PlayerRankListView:goldEggRank(ref)
    self:refreashGlobalData(nil)
end

-- 切换每一期的按钮
function PlayerRankListView:onClickArrowLeft()
    if self.m_phaseIndex <=1 then
        return
    end
    self.m_phaseIndex = self.m_phaseIndex - 1 
    self:changePhase(self.m_phaseIndex) 
end

function PlayerRankListView:onClickArrowRight()
    if self.m_phaseIndex >=self.m_maxPhaseIndex then
        return
    end
    self.m_phaseIndex = self.m_phaseIndex + 1 
    self:changePhase(self.m_phaseIndex) 
end

function PlayerRankListView:changePhase(phaseIndex)
    HeroRecruitRankCtl:requestHeroRecruitPhaseRankData(phaseIndex)
end

return PlayerRankListView


