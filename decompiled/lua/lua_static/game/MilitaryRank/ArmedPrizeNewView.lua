--@author:mm
--@date:2017.02.06

--pre decl
local Drequire = Drequire
local Dprint = Dprint

local math = math
local cc = cc
local isTouchInside = isTouchInside
local CCBLoadFile = CCBLoadFile
local CC_CMDITOA = CC_CMDITOA 
local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
local _lang = _lang
local _lang_1 = _lang_1
local _lang_2 = _lang_2
local PopupViewController = PopupViewController
local CCLoadSprite = CCLoadSprite
local ArmedRankController = ArmedRankController
local GameController = GameController
local arrayToLuaTable = arrayToLuaTable

--const
local MILITARY_RANK_AWARD_CONFIG = "military.rank.award.config" --//获取奖励界面
local MILITARY_RANK_INFO = "military.rank.info"  --//军衔主界面

--class
local ArmedPrizeNewView = class("ArmedPrizeNewView",
    function()
        return PopupBaseView:create()
    end
)

--fields
ArmedPrizeNewView.m_clickArea = nil --CCSafeObject<cc.Node>
ArmedPrizeNewView.m_scrollNode = nil --CCSafeObject<cc.Node>
ArmedPrizeNewView.m_labelTitle = nil --CCSafeObject<CCLabelIF>
ArmedPrizeNewView.m_isLevelState = false --bool
ArmedPrizeNewView.descPanel = nil --CCSafeObject<ItemDescPanel>

--functions
function ArmedPrizeNewView:create(isLevelState) --view|bool
    local ret = ArmedPrizeNewView.new()
    if (ret and ret:initView(isLevelState)) then
        --
    else
        ret =  nil
    end
    return ret
end

function ArmedPrizeNewView:initView(isLevelState)
    if self:init(true) == false then
        Dprint("ArmedPrizeNewView init error")
        return false
    end

    self._configReady = false
    self._awardReady = false
    self._configData = nil
    self._awardData = nil

    CCLoadSprite:doResourceByCommonIndex(11, true)
    CCLoadSprite:doResourceByCommonIndex(306, true)   
    
    self:setIsHDPanel(true)
    
    self.m_isLevelState=isLevelState
    if CCBLoadFile("ArmedAwardShow_Lua.ccbi", self) == nil then
        return false
    end

    local winSize = cc.Director:getInstance():getWinSizeInPixels()
    local nodeSize = self.m_nodeBase:getContentSize()
    self.m_nodeBase:setPositionY((winSize.height - nodeSize.height) / 2)

    registerTouchHandler(self)
    registerNodeEventHandler(self)
    
    if (not self.m_isLevelState) then
        self.m_labelTitle:setString(_lang("684943"))
        local dataArr = ArmedRankController:call("getInstance"):call("getArmedPrizeArr") --ccarray
        if (dataArr ~= nil) then
            self._configData = arrayToLuaTable(dataArr)
            self._configReady = true
        else
            local ArmedCommand = Drequire("game.command.ArmedCommand")
            local function laFunc(dictTable, dict)
                self:getDataCallBack(dictTable, dict)
            end
            local cmd = ArmedCommand:create(MILITARY_RANK_AWARD_CONFIG, laFunc)
            cmd:sendAndRelease()
        end

        local ArmedCommand = Drequire("game.command.ArmedCommand")
        local function laFunc(dictTable, dict)
            dump(dictTable, "dictTable")
            self:getRankInfoCallBack(dictTable, dict)
        end
        local cmd = ArmedCommand:create(MILITARY_RANK_INFO, laFunc)
        cmd:sendAndRelease()

        -- GameController:call("getInstance"):call("showWaitInterface")
    else
        self.m_labelTitle:setString(_lang("171078"))
        local arrayT = {}
        for i = 0, 13, 1 do
            arrayT[i + 1] = tostring(i+20018001)
        end
        self:setScrollView(arrayT)
    end
    self.descPanel=nil
    
    return true
end

function ArmedPrizeNewView:getDataCallBack(dictTable, dict)
    self._configReady = true
    local info = dict
    local dataArr = info:objectForKey("awardArr")

    ArmedRankController:call("getInstance"):call("updateArmedPrizeArr", dataArr)
    
    local prizeArr = ArmedRankController:call("getInstance"):call("getArmedPrizeArr")
    self._configData = arrayToLuaTable(prizeArr)
    if self._awardReady then
        -- GameController:call("getInstance"):call("removeWaitInterface")
        self:setScrollViewNew()
    end
end

function ArmedPrizeNewView:getRankInfoCallBack(dictTable, dict)
    utils.dump(dictTable)
    self._awardReady = true
    self._awardData = dictTable["awardArr"]
    if self._configReady then
        -- GameController:call("getInstance"):call("removeWaitInterface")
        self:setScrollViewNew()
    end
end

function ArmedPrizeNewView:setScrollViewNew()
    self.m_scrollNode:removeAllChildren()
    
    local rewardHeight = 0
    local scrollLayer = cc.Node:create()
    local designScale =1
    if (CCCommonUtils:isIosAndroidPad()) then
        designScale=2
    end

    --我的奖励高度
    local myAwardHeight = 0

    --我的奖励
    if not table.isNilOrEmpty(self._awardData) then
        myAwardHeight = 150 * designScale
        rewardHeight = myAwardHeight
        local designScale =1
        if (CCCommonUtils:isIosAndroidPad()) then
            designScale=2
        end

        local myAwardCell = self:createMyAwardCell()
        myAwardCell:setScale(designScale)
        myAwardCell:setPosition(5 * designScale, 0)
        scrollLayer:addChild(myAwardCell)

        local lineSprite1 = CCLoadSprite:createSprite("commond520_TIPS_line.png")
        local lineSprite2 = CCLoadSprite:createSprite("commond520_TIPS_line.png")
        lineSprite1:setAnchorPoint(cc.p(1, 0.5))
        lineSprite2:setAnchorPoint(cc.p(0, 0.5))
        lineSprite1:setPosition(self.m_scrollNode:getContentSize().width / 2, (20 + myAwardCell:getContentSize().height) * designScale)
        lineSprite2:setPosition(self.m_scrollNode:getContentSize().width / 2, (20 + myAwardCell:getContentSize().height) * designScale)
        lineSprite2:setFlipX(true)
        scrollLayer:addChild(lineSprite1)
        scrollLayer:addChild(lineSprite2)
    end
    
    --排名奖励
    local ArmedPrizeCell = Drequire("game.MilitaryRank.ArmedPrizeCell")
    local count = #self._configData
    for i = count - 1, 0, -1 do
        local cell = nil
        if (self.m_isLevelState) then
            local levelId = self._configData[i + 1] --string
            cell = ArmedPrizeCell:create(nil, levelId, i%2==0, self)
        else
            local dic = self._configData[i + 1] --dictT
            cell = ArmedPrizeCell:create(dic, "", i%2==0, self)
        end
        cell:setScale(designScale)
        scrollLayer:addChild(cell)
        local posX = 5*designScale
        local posY = rewardHeight
        rewardHeight = rewardHeight + cell:getContentSize().height * designScale
        cell:setPosition(cc.p(posX, posY))
    end

    local m_scrollView = cc.ScrollView:create(self.m_scrollNode:getContentSize())
    m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollNode:addChild(m_scrollView,100)
    
    m_scrollView:setContainer(scrollLayer)
    
    scrollLayer:setContentSize(cc.size(m_scrollView:getViewSize().width, rewardHeight))
    scrollLayer:setPosition(cc.p(0, m_scrollView:getViewSize().height-scrollLayer:getContentSize().height))
    m_scrollView:updateInset()
end

function ArmedPrizeNewView:createMyAwardCell()
    local cellWidth = 562.5
    local cellHeight = 108
    local fontSize = 24

    local node = cc.Node:create()
    node:setContentSize(cc.size(cellWidth, cellHeight))
    local labelTitle = cc.Label:createWithSystemFont("", "Helvetica", 22)
    labelTitle:setColor(cc.c3b(84, 50, 3))
    labelTitle:setAnchorPoint(cc.p(0, 0.5))
    node:addChild(labelTitle)
    labelTitle:setDimensions(170, 0)
    labelTitle:setPosition(cc.p(30, cellHeight/2))

    local ArmedPrizeNode = Drequire("game.MilitaryRank.ArmedPrizeNode")
    
    labelTitle:setString(_lang("195023") .. ":")
    local itemArr = {}
    for k ,v in ipairs(self._awardData) do
        local data = {}
        data.item = v.value.id
        data.num = v.value.num
        table.insert(itemArr, data)
    end

    local count = #itemArr
    for i = 0, count - 1, 1 do
        if (i > 4) then
            break
        end
        local reward = itemArr[i + 1] --dictT
        local cell = ArmedPrizeNode:create(reward, true)
        cell:setDelegate(self)
        cell:setScale(0.6)
        cell:setPosition(cc.p(150+i*(cell:getContentSize().width*0.6+10), 108/2-cell:getContentSize().height*0.3))
        node:addChild(cell)
    end

    return node
end

function ArmedPrizeNewView:onEnter()
    -- PopupBaseView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)
end

function ArmedPrizeNewView:onExit()
    self:setTouchEnabled(false)
    self._configReady = false
    self._awardReady = false
    self._configData = nil
    self._awardData = nil
    GameController:call("getInstance"):call("removeWaitInterface")
    -- PopupBaseView:onExit()
end

function ArmedPrizeNewView:onTouchBegan(x, y)
    Dprint("ArmedPrizeNewView:onTouchBegan(x, y) =", x, y)
    if (self.descPanel ~= nil) then
        self.descPanel:removeFromParentAndCleanup()
        self.descPanel = nil
    end
    return true
end

function ArmedPrizeNewView:onTouchMoved( x,y )
    -- body
end

function ArmedPrizeNewView:onTouchEnded(x, y)
    Dprint("ArmedPrizeNewView:onTouchEnded(x, y) =", x, y)
    local view = PopupViewController:call("getInstance"):call("getCurrentPopupView")
    -- if ( not isTouchInside(self.m_clickArea, x, y) and view == self) then --TODO: 这里对userdata的判断能起作用否。
    if ( not isTouchInside(self.m_clickArea, x, y) ) then
        self:closeSelf()
    end
end


function ArmedPrizeNewView:armedPrizeClick(itemId, worldPoint) --void|string,cc.p
    if (self.descPanel ~= nil) then
        self.descPanel:removeFromParentAndCleanup()
    end
    local designScale =1
    if (CCCommonUtils:isIosAndroidPad()) then
        designScale=2
    end

    local nodePoint = self.m_scrollNode:convertToNodeSpace(worldPoint)
    if (nodePoint.y <= self.m_scrollNode:getContentSize().height) and (nodePoint.y > 0) then
        local ItemDescPanel = Drequire("game.MilitaryRank.ItemDescPanel")
        self.descPanel = ItemDescPanel:create(itemId)
        self.descPanel:setScale(designScale)
        self:addChild(self.descPanel)
        local itemSize = 66
        local panelPoint = cc.p(cc.Director:getInstance():getIFWinSize().width/2-self.descPanel:getContentSize().width*designScale/2, worldPoint.y+(itemSize+15)*designScale)
        self.descPanel:setPosition(self:convertToNodeSpace(panelPoint))
        self.descPanel:addArrow(cc.p(itemSize*designScale/2+worldPoint.x,worldPoint.y+(itemSize+5)*designScale))
    end
end

function ArmedPrizeNewView:setScrollView(dataArr) --void|arrayT
    self.m_scrollNode:removeAllChildren()
    
    local rewardHeight = 0
    local scrollLayer = cc.Node:create()
    local designScale =1
    if (CCCommonUtils:isIosAndroidPad()) then
        designScale=2
    end
    
    local ArmedPrizeCell = Drequire("game.MilitaryRank.ArmedPrizeCell")
    local count = #dataArr
    for i = count - 1, 0, -1 do
        local cell = nil
        if (self.m_isLevelState) then
            local levelId = dataArr[i + 1] --string
            cell = ArmedPrizeCell:create(nil, levelId, i%2==0, self)
        else
            local dic = dataArr[i + 1] --dictT
            cell = ArmedPrizeCell:create(dic, "", i%2==0, self)
        end
        cell:setScale(designScale)
        scrollLayer:addChild(cell)
        local posX = 5*designScale
        local posY = rewardHeight
        rewardHeight = rewardHeight + cell:getContentSize().height * designScale
        cell:setPosition(cc.p(posX, posY))
    end
    local m_scrollView = cc.ScrollView:create(self.m_scrollNode:getContentSize())
    m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollNode:addChild(m_scrollView,100)
    
    m_scrollView:setContainer(scrollLayer)
    
    scrollLayer:setContentSize(cc.size(m_scrollView:getViewSize().width, rewardHeight))
    scrollLayer:setPosition(cc.p(0, m_scrollView:getViewSize().height-scrollLayer:getContentSize().height))
    m_scrollView:updateInset()
end

return ArmedPrizeNewView





