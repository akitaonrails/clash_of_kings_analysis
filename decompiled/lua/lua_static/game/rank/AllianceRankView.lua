--@author: mm
--@date: 2016-12-13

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
--local gd = GlobalData:call("shared")

local arlc_path = "game.rank.AllianceRankListCell"
-- package.loaded[arlc_path] = nil
local AllianceRankListCell = Drequire(arlc_path)

local arl_cmd_path = "game.command.AllianceRankListCommand"
local akrl_cmd_path = "game.command.AllianceKillRankListCommand"


-- package.loaded[arl_cmd_path] = nil
-- package.loaded[akrl_cmd_path] = nil

--const
local TOP_HEIGHT_HD = 154
local ALLIANCE_RANK = "alliance.rank"

--class
local AllianceRankView = class("AllianceRankView",
    function()
        return PopupBaseView:create()
    end
)

--fields
AllianceRankView.m_infoList = nil -- CCSafeObject<CCNode>
AllianceRankView.m_buildBG = nil --CCSafeObject<CCScale9Sprite> 
AllianceRankView.m_rankTitle = nil --CCSafeObject<CCLabelIF> 
AllianceRankView.m_rankText = nil --CCSafeObject<CCLabelIF> 
AllianceRankView.m_textTitle1 = nil --CCSafeObject<CCLabelIF> 
AllianceRankView.m_textTitle2 = nil --CCSafeObject<CCLabelIF> 
AllianceRankView.m_totalNode = nil --CCSafeObject<CCNode>
AllianceRankView.m_tabView = nil --CCSafeObject<CCTableView> 
AllianceRankView.m_type = 0 --int
AllianceRankView.m_isgetAllCommand = false--bool
AllianceRankView.m_data = nil --CCSafeObject<CCArray> 
AllianceRankView.m_allianceList = nil --vector<AllianceRankInfo*>
AllianceRankView.m_cityLv = 0 --int
AllianceRankView.m_time = 0.0 --double
AllianceRankView.m_waiteNode = nil --CCNode* 
AllianceRankView.m_waitInterface = nil --WaitInterface* 

--functions
function AllianceRankView:create(type) --view|int
    local view = AllianceRankView.new()
    if view:initView(type) == false then
        return nil
    end
    return view
end

function AllianceRankView:initView(type)
    if type == nil then
        return false
    end

    if self:init(true) == false then
        Dprint("AllianceRankView init error")
        return false
    end

    self.m_type = type

    self:setIsHDPanel(true)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 205, true)

    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "AllianceRank_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("AllianceRankView loadccb error")
        return false
    else
        Dprint("AllianceRankView loadccb done")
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

    local name = ""
    local tile2= ""
    if (self.m_type==1 ) then
        name = _lang("108102") .. " " .. _lang("102163") .. " " .. _lang("108100")
        tile2 = _lang("102163")
        self.m_rewardNode:setVisible(false)
    elseif(self.m_type==2) then
        name = _lang("108102") .. " " .. _lang("108108")
        tile2 = _lang("108109")
        self.m_rewardNode:setVisible(false)
    -- elseif(self.m_type==3) then 
    --     name = getLang("160667")
    elseif(self.m_type==3) then 
        name = getLang("160670")
        tile2 = getLang("160672")
        self.m_rewardNode:setVisible(true)
        self.m_tipBtn:setVisible(false)
    elseif self.m_type == 4 then 
        name = _lang("108102") .. " " .. _lang("102163") .. " " .. _lang("108100")
        tile2 = getLang("102163")
        self.m_rewardNode:setVisible(false)
        self.m_rankTitle:setVisible(false)
        self.m_tipBtn:setVisible(false)
    end
    self:setTitleName(name)
    self.m_textTitle2:setString(tile2)

    return true
end

function AllianceRankView:onEnter()
    -- CCNode:onEnter()
    registerScriptObserver(self, self.refreashData, ALLIANCE_RANK)
end

function AllianceRankView:onExit()
    if (self.m_waitInterface ~= nil) then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
    unregisterScriptObserver(self, ALLIANCE_RANK)
    -- CCNode:onExit()
end

function AllianceRankView:getRankData()
    self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1", self.m_waiteNode)
    local wiNodeSize = self.m_waiteNode:getContentSize()
    self.m_waitInterface:setPosition(cc.p(wiNodeSize.width/2, wiNodeSize.height/2))
    if (self.m_type == 1) then
        local AllianceRankListCommand = Drequire(arl_cmd_path)
        local cmd = AllianceRankListCommand.create()
        cmd:send()
        Dprint("AllianceRankView:getRankData() send AllianceRankListCommand")
    elseif (self.m_type == 2) then
        local AllianceKillRankListCommand = Drequire(akrl_cmd_path)
        local cmd = AllianceKillRankListCommand.create()
        cmd:send()
        Dprint("AllianceRankView:getRankData() send AllianceKillRankListCommand")
    elseif (self.m_type == 3) then 
        local cmd = Drequire("game.command.AllianceLegendRankCmd").create(0)
        local params = {}cmd:send()
    elseif self.m_type == 4 then
        utils.requestServer('milestone.powerRank', params, nil, function(tbl)
            if (self.m_waitInterface ~= nil) then
                self.m_waitInterface:call("remove")
                self.m_waitInterface = nil
            end
            self.m_data = {}
            local allianceRanking = tbl.rankList or {}
            for i = 1, #allianceRanking, 1 do
                self.m_data[i] = allianceRanking[i]
            end
            self.m_tabView:reloadData()
            self.m_rankText:setString("")
        end )
    end
end

function AllianceRankView:updateInfo()
    local gd = GlobalData:call("shared")
    local rankListInfo = gd:getProperty("rankListInfo")
    if (not gd:getProperty("playerInfo"):call("isInAlliance")) then
        self.m_rankText:setString("")
        self.m_rankTitle:setString(_lang("108105"))
        self.m_rankTitle:setAnchorPoint(cc.p(0.5, 0.5))
        self.m_rankTitle:setPositionX(0)
    else
        self.m_rankText:setString(CC_ITOA(rankListInfo:getProperty("allianceRank")))
    end

    self.m_data = nil
    self.m_data = {}

    self.m_allianceList = rankListInfo:getProperty("allianceRankList")

    for i = 1, #self.m_allianceList, 1 do
        self.m_data[i] = self.m_allianceList[i]
    end

    self.m_tabView:reloadData()
end

function AllianceRankView:refreashData(p) -- void|obj*
    if (self.m_waitInterface ~= nil) then
        self.m_waitInterface:call("remove")
        self.m_waitInterface = nil
    end
    self:updateInfo()
end

function AllianceRankView:cellSizeForTable(table)
    return 625, 130
end

function AllianceRankView:tableCellAtIndex(table, idx) -- cell|
    if (idx >= #self.m_data) then
        return nil
    end
    
    local cell = table:dequeueCell() --AllianceRankListCell
    if (idx < #self.m_data) then
        info = self.m_data[idx + 1] --PlayerRankInfo*
        if(cell) then
            cell:setData(info,idx,self.m_type)
        else
            cell = AllianceRankListCell:create(info,idx,self.m_type,self.m_infoList)
        end
    end
    return cell
end

function AllianceRankView:numberOfCellsInTableView(table)
    return math.ceil(#self.m_data / 1)
end

function AllianceRankView:onTipBtnClick(pSender, pCCControlEvent)
    -- local title = _lang("108102") .. " " .. _lang("102163") .. " " .. _lang("108100") --那要这个title干什么？
    PopupViewController:call("addPopupView", TipsView:call("create", _lang("108106")))
end

function AllianceRankView:onRewardBtnClick( pSender, pCCControlEvent )
    local view = Drequire("game.AllianceLegend.AllianceLegendGlobalRewardView"):create( )
    PopupViewController:addPopupView(view)
end


return AllianceRankView

