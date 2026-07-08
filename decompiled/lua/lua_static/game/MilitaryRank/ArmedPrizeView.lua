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

--class
local ArmedPrizeView = class("ArmedPrizeView",
    function()
        return PopupBaseView:create()
    end
)

--fields
ArmedPrizeView.m_clickArea = nil --CCSafeObject<cc.Node>
ArmedPrizeView.m_scrollNode = nil --CCSafeObject<cc.Node>
ArmedPrizeView.m_labelTitle = nil --CCSafeObject<CCLabelIF>
ArmedPrizeView.m_isLevelState = false --bool
ArmedPrizeView.descPanel = nil --CCSafeObject<ItemDescPanel>

--functions
function ArmedPrizeView:create(isLevelState) --view|bool
    local ret = ArmedPrizeView.new()
    if (ret and ret:initView(isLevelState)) then
        --
    else
        ret =  nil
    end
    return ret
end

function ArmedPrizeView:initView(isLevelState)
    if self:init(true) == false then
        Dprint("ArmedPrizeView init error")
        return false
    end

    CCLoadSprite:doResourceByCommonIndex(11, true)
    CCLoadSprite:doResourceByCommonIndex(306, true)   
    
    self:setIsHDPanel(true)
    
    self.m_isLevelState=isLevelState
    if CCBLoadFile("ArmedAwardShow_Lua.ccbi", self) == nil then
        return false
    end

    registerTouchHandler(self)
    registerNodeEventHandler(self)
    
    if (not self.m_isLevelState) then
        self.m_labelTitle:setString(_lang("171024"))
        local dataArr = ArmedRankController:call("getInstance"):call("getArmedPrizeArr") --ccarray
        if (dataArr ~= nil) then
            self:setScrollView(arrayToLuaTable(dataArr))
        else
            GameController:call("getInstance"):call("showWaitInterface")
            local ArmedCommand = Drequire("game.command.ArmedCommand")
            local function laFunc(dictTable, dict)
                self:getDataCallBack(dictTable, dict)
            end
            local cmd = ArmedCommand:create(MILITARY_RANK_AWARD_CONFIG, laFunc)
            cmd:sendAndRelease()
        end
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

function ArmedPrizeView:getDataCallBack(dictTable, dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local info = dict
    local dataArr = info:objectForKey("awardArr")

    ArmedRankController:call("getInstance"):call("updateArmedPrizeArr", dataArr)
    
    local prizeArr = ArmedRankController:call("getInstance"):call("getArmedPrizeArr")
    self:setScrollView(arrayToLuaTable(prizeArr))
end

function ArmedPrizeView:onEnter()
    -- PopupBaseView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)
end

function ArmedPrizeView:onExit()
    self:setTouchEnabled(false)
    GameController:call("getInstance"):call("removeWaitInterface")
    -- PopupBaseView:onExit()
end

function ArmedPrizeView:onTouchBegan(x, y)
    Dprint("ArmedPrizeView:onTouchBegan(x, y) =", x, y)
    if (self.descPanel ~= nil) then
        self.descPanel:removeFromParentAndCleanup()
        self.descPanel = nil
    end
    return true
end

function ArmedPrizeView:onTouchMoved( x,y )
    -- body
end

function ArmedPrizeView:onTouchEnded(x, y)
    Dprint("ArmedPrizeView:onTouchEnded(x, y) =", x, y)
    local view = PopupViewController:call("getInstance"):call("getCurrentPopupView")
    -- if ( not isTouchInside(self.m_clickArea, x, y) and view == self) then --TODO: 这里对userdata的判断能起作用否。
    if ( not isTouchInside(self.m_clickArea, x, y) ) then
        self:closeSelf()
    end
end


function ArmedPrizeView:armedPrizeClick(itemId, worldPoint) --void|string,cc.p
    if (self.descPanel ~= nil) then
        self.descPanel:removeFromParentAndCleanup()
    end
    local designScale =1
    if (CCCommonUtils:isIosAndroidPad()) then
        designScale=2
    end
    local ItemDescPanel = Drequire("game.MilitaryRank.ItemDescPanel")
    self.descPanel = ItemDescPanel:create(itemId)
    self.descPanel:setScale(designScale)
    self:addChild(self.descPanel)
    local itemSize = 66
    local panelPoint = cc.p(cc.Director:getInstance():getIFWinSize().width/2-self.descPanel:getContentSize().width*designScale/2, worldPoint.y+(itemSize+15)*designScale)
    self.descPanel:setPosition(self:convertToNodeSpace(panelPoint))
    self.descPanel:addArrow(cc.p(itemSize*designScale/2+worldPoint.x,worldPoint.y+(itemSize+5)*designScale))
end

function ArmedPrizeView:setScrollView(dataArr) --void|arrayT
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

--该方法并没有被调用，留档。
function ArmedPrizeView:getPrizeNode(item) --CCNode*|dict*
    -- int itemSize=110
    -- cc.Node *node=cc.Node:create()
    
    -- auto back = CCLoadSprite:createSprite("icon_kuang.png")
    -- node:addChild(back)
    -- back:setPosition(cc.p(55, 55))
    
    -- node:setContentSize(cc.size(itemSize, itemSize))
    -- int color=1
    -- string tmpCellName = ""
    -- string picName = ""
    -- string m_itemId = item:valueForKey("item"):getCString()
    -- auto& toolInfo = ToolController:getInstance():getToolInfoById(atoi(m_itemId.c_str()))
    -- tmpCellName = toolInfo.getName()
    -- picName = toolInfo.icon + ".png"
    -- color = toolInfo.color
    -- int number=item:valueForKey("num"):intValue()
    -- auto pic = CCLoadSprite:createSprite(picName.c_str())
    -- if(pic)
    -- {
    --     if (color>=0) {
    --         auto iconBg = CCLoadSprite:createSprite(CCCommonUtils:getToolBgByColor(color).c_str())
    --         CCCommonUtils:setSpriteMaxSize(iconBg,itemSize,true)
    --         node:addChild(iconBg)
    --         iconBg:setPosition(cc.p(itemSize/2, itemSize/2))
    --     }
    --     CCCommonUtils:setSpriteMaxSize(pic, itemSize, true)
    --     node:addChild(pic)
    --     pic:setPosition(cc.p(itemSize/2, itemSize/2))
    -- }
    
    -- //CCCommonUtils:createGoodsIcon(toolInfo.itemId, node, CCSize(110, 110))
    
    -- std:string strNumber=Value(number).asString()
    -- auto label = Label:createWithSystemFont(strNumber, "Helvetica", 35)
    -- node:addChild(label)
    -- label:setAnchorPoint(cc.p(1, 0))
    -- label:setPosition(cc.p(node:getContentSize().width-5, 5))
    -- return node
end

return ArmedPrizeView





