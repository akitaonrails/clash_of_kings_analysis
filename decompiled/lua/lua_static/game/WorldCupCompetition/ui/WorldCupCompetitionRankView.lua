
local WorldCupCompetitionRankView = class("WorldCupCompetitionRankView", PopupBaseView)


local WorldCupCompetitionCtl = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance()
local MSG_CHAMPION_INFO = "fifa2026WorldCupGuess.champion_info"
local MSG_CHAMPION_GUESS = "fifa2026WorldCupGuess.champion"

local WorldCupCompetitionRankCell = class("WorldCupCompetitionRankCell", function() return cc.Layer:create() end)

local function safeNumber(v, defaultValue)
    local n = tonumber(v)
    if n == nil then return defaultValue or 0 end
    return n
end

local function normalizeTimeStamp(v)
    local n = safeNumber(v, 0)
    if n > 9999999999 then
        n = math.floor(n / 1000)
    end
    return n
end

local function setLabelText(ui, keys, text)
    for _, key in ipairs(keys) do
        local n = ui and ui[key]
        if n and not tolua.isnull(n) and n.setString then
            n:setString(tostring(text or ""))
            return true
        end
    end
    return false
end

function WorldCupCompetitionRankCell:create(data, idx)
    local node = WorldCupCompetitionRankCell.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionRankCell_ui"):create(node)
    node:initNode(data, idx)
    return node
end

function WorldCupCompetitionRankCell:initNode(data, idx)
    self:refreshCell(data, idx)
end

function WorldCupCompetitionRankCell:setOwner(owner)
  
    self:updateTouchEnabled()
end

function WorldCupCompetitionRankCell:updateTouchEnabled()
    -- if not self.m_touchLayer or tolua.isnull(self.m_touchLayer) then
    --     return
    -- end
    -- local locked = self.m_owner and self.m_owner.isChampionGuessLocked and self.m_owner:isChampionGuessLocked()
    -- self.m_touchLayer:setTouchEnabled(not locked)
end



function WorldCupCompetitionRankCell:refreshCell(data, idx,totalPerson)
    self.m_data = data or {}
    self.m_idx = idx

 

    local touchNode = self.ui and (self.ui.m_touchNode or self.ui.m_bg or self.ui.m_cardNode)
    if not touchNode or tolua.isnull(touchNode) then
        touchNode = self
    end

    if not self.m_touchLayer then
        self.m_touchLayer = cc.Layer:create()
        self.m_touchLayer:setAnchorPoint(ccp(0, 0))
        self.m_touchLayer:setPosition(ccp(0, 0))
        self:addChild(self.m_touchLayer, 9999)
        local function touchHandle(eventType, x, y)
            if eventType == "began" then
                return self:onTouchBegan(x, y)
            elseif eventType == "ended" then
                self:onTouchEnded(x, y)
            end
        end
        self.m_touchLayer:registerScriptTouchHandler(touchHandle)
        self.m_touchLayer:setTouchEnabled(true)
        self.m_touchLayer:setSwallowsTouches(false)
    end
    self.m_touchLayer:setContentSize(touchNode:getContentSize())

    self.ui.m_name:setString(data.userInfo.name)
    self.ui.m_power:setString(CC_CMDITOAL(data.score))
    self.ui.m_rankBg:setVisible(false)
    self.ui.m_colorBg:setVisible(true)
    if tonumber(data.rank) <= 3 then
        self.ui.m_rank:setString("")
        self.ui.m_rankBg:setVisible(true)
        self.ui.m_rankBg:setSpriteFrame(CCLoadSprite:call("loadResource", "wwc_rank_"..data.rank..".png"))
        self.ui.m_colorBg:setDisplayFrame(CCLoadSprite:call("loadResource", "wwc_bg_color_"..data.rank..".png"))
    else
        self.ui.m_colorBg:setVisible(false)
        self.ui.m_rank:setString(data.rank)
    end

	self:createHead(data.userInfo)
    self:updateTouchEnabled()
end

function WorldCupCompetitionRankCell:createHead(u_info)
     --头像
    local u_info = u_info
    self.ui.m_head:removeAllChildren()
    
    local pic = u_info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end
    local head = CCLoadSprite:call("createSprite", pic)

    CCCommonUtilsForLua:call("setSpriteMaxSize", head, 60, true)
    self.ui.m_head:addChild(head)
    local picVer = tonumber(u_info.picVer or 0)
    local uid = u_info.uid
    self.uid = uid
    local m_headImgNode = HFHeadImgNode:call("create")
    if CCCommonUtilsForLua:call("isUseCustomPic", picVer) then
        m_headImgNode:call(
            "initHeadImgUrl2",
            self.ui.m_head,
            CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer),
            1.0,
            60,
            true
        )
    end

end

function WorldCupCompetitionRankCell:onTouchBegan(x, y)
    if self.m_owner and self.m_owner.isChampionGuessLocked and self.m_owner:isChampionGuessLocked() then
        return false
    end
    local pos = self:convertToNodeSpace(ccp(x, y))
    local size = self:getContentSize()
    local rect = cc.rect(0, 0, size.width, size.height)
    return cc.rectContainsPoint(rect, pos)
end

function WorldCupCompetitionRankCell:onTouchEnded(x, y)
    if self.m_owner and self.m_owner.isChampionGuessLocked and self.m_owner:isChampionGuessLocked() then
        return
    end
    if not self:onTouchBegan(x, y) then
        return
    end
    if self.m_owner and self.m_owner.onClickChampionCell then
        self.m_owner:onClickChampionCell(self.m_data)
    end
end

function WorldCupCompetitionRankCell:onEnter()
   
end

function WorldCupCompetitionRankCell:onExit()
   
end


local TournamentControllerInst = TournamentControllerInst

function WorldCupCompetitionRankView:ctor()
	
end
   

function WorldCupCompetitionRankView:create(height)
    local view = WorldCupCompetitionRankView.new()
    Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionRank_ui"):create(view, 0)
    if view:initView(height) then return view end
end

function WorldCupCompetitionRankView:onEnter()

	gNotifierCenter:listen("fifa2026WorldCupGuess.rank", self.onChampionRanksNotify, self)
    -- scheduleUpdate(self, function(_, dt)
    --     if tolua.isnull(self) then
    --         return
    --     end
    --     self:update(dt)
    -- end)

  
end

function WorldCupCompetitionRankView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function WorldCupCompetitionRankView:onExit()
	
	gNotifierCenter:ignore("fifa2026WorldCupGuess.rank", self.onChampionRanksNotify, self)

	--unscheduleUpdate(self)
end

function WorldCupCompetitionRankView:initView(height)
	self.m_data = {}
    self.m_showArr = {}

    self.m_cmd = require("game.WorldCupCompetition.WorldCupCompetitionCtl").getInstance():getCmd()
    
    self.m_cmd:reqChampionGuessbetRank(1,50)
   
    return true
end

function WorldCupCompetitionRankView:initTableView()
    local listNode = self.ui and (self.ui.m_listNode or self.ui.m_contentNode or self.ui.m_tableNode)
    if not listNode or tolua.isnull(listNode) then
        return
    end
    local listSize = listNode:getContentSize()
    self.m_tableView = cc.TableView:create(listSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:setPosition(ccp(0, 0))
    listNode:addChild(self.m_tableView)

    self.m_tableView:registerScriptHandler(function()
        return 610, 80
    end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function()
        return #self.m_data
    end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(function(_, idx)
        return self:tableCellAtIndex(idx)
    end, cc.TABLECELL_SIZE_AT_INDEX)
end

function WorldCupCompetitionRankView:tableCellAtIndex(idx)
    local cell = self.m_tableView:dequeueCell()
    if not cell then
        cell = cc.TableViewCell:new()
    end
    cell:removeAllChildren()

    local teamData = self.m_data[idx+1]
    if teamData then
        local card = WorldCupCompetitionRankCell:create(teamData, idx)
        card:setOwner(self)
        
        cell:addChild(card)
    end
 
    return cell
end

function WorldCupCompetitionRankView:getCurrentSelectCode()
    if not string.isNilOrEmpty(self.m_guessCode) then
        return self.m_guessCode
    end
    return self.m_selectCode
end

function WorldCupCompetitionRankView:isChampionGuessLocked()
    return not string.isNilOrEmpty(self.m_guessCode)
end

function WorldCupCompetitionRankView:onClickChampionCell(teamData)
    if not teamData then
        return
    end
    if not string.isNilOrEmpty(self.m_guessCode) then
        return
    end
    self.m_selectCode = tostring(teamData.code or "")
    if self.m_tableView then
        self.m_tableView:reloadData()
    end
end


function WorldCupCompetitionRankView:onChampionRanksNotify(params)
   
    self:refreshData(params)
end



function WorldCupCompetitionRankView:refreshData(tbl)
    self.m_data = tbl.serverRanking or {}

    self:initTableView()
    if self.m_tableView then
        self.m_tableView:reloadData()
    end
    local myRank = {}
    for key, v in pairs(self.m_data) do
        if tonumber(tbl.myRank) == tonumber(v.rank) then
            myRank = v
            break
        end
    end
    if table.isNilOrEmpty(myRank) then return end

    self.ui.m_headNode:removeAllChildren()
    local pic = myRank.userInfo.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end


    -- local head = CCLoadSprite:call("createSprite", pic)
    -- head:setScale(0.5)
    local picfraId = ""
    if myRank.userInfo.picVer and myRank.userInfo.picVer ~= "" then 
        picfraId = myRank.userInfo.picVer
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
    local info_picfraId = playerInfo:getProperty("picfraId")
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 55)

    --local head = CCCommonUtilsForLua:call("makeUserHeadIcon",myRank.uid, pic, picfraId, 0, 65)
    self.ui["m_headNode"]:addChild(headIcon)

   
   self.ui.m_pLabelTTF55:setString(getLang("150310",tbl.myRank))
end

function WorldCupCompetitionRankView:update(dt)
    if tolua.isnull(self) then
        return
    end
 
    local nowTime = getTimeStamp()

    if self.ui.m_activityTimeLab and not tolua.isnull(self.ui.m_activityTimeLab) then
        local actEnd = tonumber(self.m_activityEndTime) or 0
        local desc
        if actEnd > nowTime then
            desc = getLang("53171804", format_time(actEnd - nowTime))
        else
            desc = getLang("53171810")
        end
        self.ui.m_activityTimeLab:setString(desc)
    end

    local endT = tonumber(self.m_endTime) or 0
    if self.ui.m_timeLab and not tolua.isnull(self.ui.m_timeLab) then
        if endT > nowTime then
            self.ui.m_timeLab:setString(format_time(endT - nowTime))
        else
            self.ui.m_timeLab:setString(format_time(0))
        end
    end

    local bettingOpen = endT > nowTime
    if self._championBettingOpen ~= bettingOpen then
        self._championBettingOpen = bettingOpen
        self:refreshButtonState()
    end
end





function WorldCupCompetitionRankView:onPlaceBetClick()
    if string.isNilOrEmpty(self.m_selectCode) then
        LuaController:flyHint("", "", getLang("53171802"))
        return
    end
   
    local rewardNum = 0
    for _, v in ipairs(self.m_showArr or {}) do
        if tostring(v.code or "") == tostring(self.m_selectCode) then
            rewardNum = safeNumber(v.num, 0)
            break
        end
    end
    local content = getLang("53171808", self.m_selectCode, tostring(rewardNum))
    local callfunc = cc.CallFunc:create(function()
        self.m_cmd:reqChampionGuess(self.m_selectCode)
    end)
    YesNoDialog:call("show", content, callfunc)
end

-- 结果
function WorldCupCompetitionRankView:onResultClick()
   

    local view = Drequire("game.WorldCupCompetition.ui.WorldCupCompetitionRecord"):create()
    PopupViewController:addPopupInView(view)
end

return WorldCupCompetitionRankView