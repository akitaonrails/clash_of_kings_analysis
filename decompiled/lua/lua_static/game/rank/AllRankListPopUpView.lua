--@author: mm
--@date: 2016-12-07

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local cc = cc
-- local isTouchInside = isTouchInside
-- local CC_CMDITOA = CC_CMDITOA 
local CC_ITOA = tostring
--local CCCommonUtilsForLuaForLua = CCCommonUtilsForLuaForLua
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local fbc = FunBuildController:call("getInstance")
-- local tc = ToolController:call("getInstance")
-- local ec = EquipmentController:call("getInstance")
-- local gd = GlobalData:call("shared")
-- local CCLoadSprite = CCLoadSprite
-- local WorldResourceType = WorldResourceType

--class
local AllRankListPopUpView = class("AllRankListPopUpView",
    function()
        return PopupBaseView:create()
    end
)

--fields
AllRankListPopUpView.m_buildBG = nil --SF CCScale9Sprite
AllRankListPopUpView.m_bg1 = nil
AllRankListPopUpView.m_bg2 = nil

AllRankListPopUpView.m_infoList = nil --SF CCNode
AllRankListPopUpView.m_totalNode = nil
AllRankListPopUpView.m_IOSNode = nil
AllRankListPopUpView.m_bgContainer = nil --SF CCNode
AllRankListPopUpView.m_down = nil
AllRankListPopUpView.m_scrollView = nil --SF CCScrollView

AllRankListPopUpView.m_hintText = nil -- SF LabelIFTTF
AllRankListPopUpView.m_hintText1 = nil
AllRankListPopUpView.m_facebookIcon = nil --SF Sprite
AllRankListPopUpView.m_gameCenterBtn = nil --SF CCControlButton

--functions
function AllRankListPopUpView:create()
    local view = AllRankListPopUpView.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function AllRankListPopUpView:initView()
    if self:init(true) == false then
        Dprint("AllRankListPopUpView init error")
        return false
    end

    self:setIsHDPanel(true)
    CCLoadSprite:call("doResourceByCommonIndex", 6, true)
    CCLoadSprite:call("doResourceByCommonIndex", 8, true)

    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "AllRankListView_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("AllRankListView loadccb error")
        return false
    else
        Dprint("AllRankListView loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    -- local ccbSize = nodeccb:getContentSize()
    -- local selfSize = self:getContentSize()
    -- Dprint("AllRankListPopUpView:initView() ccbSize=", ccbSize.width, "," , ccbSize.height, ", selfSize=", selfSize.width, "," , selfSize.height)
    self:setContentSize(nodeccb:getContentSize())

    self:setTitleName(_lang("105513"))

    self:changeBGHeight(self.m_buildBG)
    local dh = self:getExtendHeight()
    local ilSize = self.m_infoList:getContentSize()
    Dprint("AllRankListPopUpView:initView() ilSize=", ilSize.width, ",", ilSize.height)
    self.m_infoList:setContentSize(cc.size(ilSize.width, ilSize.height + dh))
    self.m_infoList:setPositionY(self.m_infoList:getPositionY()-dh)
    CCCommonUtilsForLua:call("makeBatchBG", self.m_totalNode, cc.Director:sharedDirector():getIFWinSize(), cc.p(0, 0), 1)
    self.m_totalNode:setPositionY(self.m_totalNode:getPositionY() - dh)
    
    self.m_scrollView = cc.ScrollView:create(self.m_infoList:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    -- self.m_scrollView:setTouchPriority(TouchPriority.Touch_Default)
    self.m_infoList:addChild(self.m_scrollView)
    
-- //    self.m_bg1:setContentSize(self.m_bg1:getContentSize()+cc.size(0, dh))
-- //    self.m_bg2:setContentSize(self.m_bg2:getContentSize()+cc.size(0, dh))
-- //    self.m_bg1:setPosition(self.m_bg1:getPosition()+cc.p(0, -dh))
-- //    self.m_bg2:setPosition(self.m_bg2:getPosition()+cc.p(0, -dh))
    self.m_down:setPosition(self.m_down:getPositionX(), self.m_down:getPositionY() - dh)

    local gd = GlobalData:call("shared")
    local gd_analyticID = gd:getProperty("analyticID")
    Dprint("gd_analyticID=", gd_analyticID)
    if (gd_analyticID == "market_global") then
        CCCommonUtilsForLua:call("setButtonTitle", self.m_gameCenterBtn, _lang("137051"))
        self.m_hintText:setString(_lang("137052"))
        self.m_facebookIcon:setDisplayFrame(CCLoadSprite:call("loadResource", "icon_google-play.png"))
        self.m_facebookIcon:setAnchorPoint(cc.p(0, 0))
        if (CCCommonUtilsForLua:isIosAndroidPad()) then
            self.m_facebookIcon:setPosition(cc.p(0, 0))
        else
            self.m_facebookIcon:setPosition(cc.p(3, 11))
        end
        self.m_facebookIcon:removeFromParent()
        self.m_gameCenterBtn:addChild(self.m_facebookIcon)
        
    else
        CCCommonUtilsForLua:setButtonTitle(self.m_gameCenterBtn, _lang("111083"))
        self.m_hintText:setString(_lang("111084"))
    end
    
    if (gd_analyticID == "AppStore" or gd_analyticID == "market_global") then
        self.m_IOSNode:setVisible(true)
        self.m_hintText1:setString("")
    else
        self.m_IOSNode:setVisible(false)
        self.m_hintText1:setString(_lang("170169"))
    end
    
    local totalAddH = self.m_infoList:getContentSize().height
    local num = 0
    while (totalAddH > 0) do
        local sprite = CCLoadSprite:call("createSprite", "Ranking_tiaomu_bg9.png")
        sprite:setAnchorPoint(cc.p(0.5, 0))
        sprite:setPositionY(num * sprite:getContentSize().height)
        totalAddH = totalAddH - sprite:getContentSize().height
        self.m_bgContainer:addChild(sprite)
        num = num + 1
    end
    
    self:refresh()
    registerNodeEventHandler(self)
    return true
end

function AllRankListPopUpView:refresh() -- void
    self.m_scrollView:getContainer():removeAllChildren()
    local curX = 3
    local curY = 0
    local cellH = 70
    if (CCCommonUtilsForLua:isIosAndroidPad()) then
        cellH = 110
    end
    
    self.m_bg1:removeFromParent()
    self.m_bg2:removeFromParent()
    self.m_scrollView:addChild(self.m_bg1)
    self.m_scrollView:addChild(self.m_bg2)
    local alBg1 = CCLoadSprite:call("createScale9Sprite","black_frame.png")
    local alBg2 = CCLoadSprite:call("createScale9Sprite", "Ranking_tiaomu_bg1.png")
    self.m_scrollView:addChild(alBg1)
    self.m_scrollView:addChild(alBg2)

    curY = curY + 5
    
    local arlscPath = "game.rank.AllRankListSmallCell"
    -- package.loaded[arlscPath] = nil
    local AllRankListSmallCell = Drequire(arlscPath)
    local otherBg1 = CCLoadSprite:call("createScale9Sprite","black_frame.png")
    local otherBg2 = CCLoadSprite:call("createScale9Sprite", "Ranking_tiaomu_bg1.png")
    self.m_scrollView:addChild(otherBg1)
    self.m_scrollView:addChild(otherBg2)

    local otherHeight = 0
    -- 最下显示的，第3批次，其他排行榜
    if CCCommonUtilsForLua:isFunOpenByKey("new_rank_recharge") then
        local tbl = {
            name = getLang("9450310"),  -- 9450310=累计充值全服排行榜
            touchFunc = function()
                local data = {
                    titleName = getLang("9450310"),
                    view1 = {
                        viewType = 1,  -- 1,排名，2奖励
                        viewInfoMsg = "paytotal.ranking",       -- 拉取消息
                        viewHideMsg = "paytotal.hideking",      -- hide名字消息
                        btnName = getLang("140477"),
                    },
                    view2 = {
                        viewType = 2,  -- 1,排名，2奖励
                        viewInfoMsg = "paytotal.global.reward",         -- 拉取消息
                        btnName = getLang("140041"),
                    },
                }
                local view = Drequire("game.rank.ActivityRankListView"):create(data)
                PopupViewController:addPopupInView(view)
            end,
        }
        local cell1 = AllRankListSmallCell:create(100, tbl)
        cell1:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell1)
        curY = curY + cellH
        otherHeight = otherHeight + cellH
    end
    if CCCommonUtilsForLua:isFunOpenByKey("new_rank_cost") then
        local tbl = {
            name = getLang("9450311"),      -- 9450311=累计消耗全服排行榜
            touchFunc = function()
                local data = {
                    titleName = getLang("9450310"),
                    view1 = {
                        viewType = 1,  -- 1,排名，2奖励
                        viewInfoMsg = "continuedcost.ranking",       -- 拉取消息
                        viewHideMsg = "continuedcost.hideking",      -- hide名字消息
                        btnName = getLang("140477"),
                    },
                    view2 = {
                        viewType = 2,  -- 1,排名，2奖励
                        viewInfoMsg = "continuedcost.global.reward",         -- 拉取消息
                        btnName = getLang("140041"),
                    },
                }
                local view = Drequire("game.rank.ActivityRankListView"):create(data)
                PopupViewController:addPopupInView(view)
            end,
        }
        local cell1 = AllRankListSmallCell:create(100, tbl)
        cell1:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell1)
        curY = curY + cellH
        otherHeight = otherHeight + cellH
    end

    if otherHeight > 0 then
        otherBg1:setPosition(cc.p(0, 0))
        otherBg2:setPosition(otherBg1:getPosition())

        otherBg1:setContentSize(cc.size(self.m_infoList:getContentSize().width, curY+10))
        otherBg2:setContentSize(otherBg1:getContentSize())
        addTestLayerColor(otherBg2, 200)
        curY = curY + 30
        otherHeight = curY
    else
        otherBg1:setVisible(false)
        otherBg2:setVisible(false)
    end

    -- 第二批次，领主排行榜
    self.m_bg1:setPosition(cc.p(0, curY-5))
    self.m_bg2:setPosition(self.m_bg1:getPosition())
    if true then
        local cell3 = AllRankListSmallCell:create(4)
        cell3:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell3)
        curY = curY + cellH
        
        local cell2 = AllRankListSmallCell:create(3)
        cell2:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell2)
        curY = curY + cellH
        
        local cell1 = AllRankListSmallCell:create(2)
        cell1:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell1)
        curY = curY + cellH
        
        local cell = AllRankListSmallCell:create(1)
        cell:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell)
        curY = curY + cellH
    end

    if (CCCommonUtilsForLua:isFunOpenByKey("wr_switch")) then
        local cell = AllRankListSmallCell:create(5)
        cell:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell)
        curY = curY + cellH
        
        local cell1 = AllRankListSmallCell:create(6)
        cell1:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell1)
        curY = curY + cellH
    end
    
    if (CCCommonUtilsForLua:isFunOpenByKey("send_flower")) then
        local cell = AllRankListSmallCell:create(7)
        cell:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell)
        curY = curY + cellH
    end
    self.m_bg1:setContentSize(cc.size(self.m_infoList:getContentSize().width, curY +10 - otherHeight))
    self.m_bg2:setContentSize(self.m_bg1:getContentSize())
    
    -- 第一批次，联盟排行榜
    curY = curY + 30
    alBg1:setPosition(cc.p(0, curY))
    alBg2:setPosition(alBg1:getPosition())
    curY = curY + 5
    if true then--//联盟排行榜
        local cell1 = AllRankListSmallCell:create(21)
        cell1:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell1)
        curY = curY + cellH
        
        local cell = AllRankListSmallCell:create(20)
        cell:setPosition(cc.p(curX, curY))
        self.m_scrollView:addChild(cell)
        curY = curY + cellH
    end

    alBg1:setContentSize(cc.size(self.m_infoList:getContentSize().width, cellH*2+10))
    alBg2:setContentSize(alBg1:getContentSize())
    
    self.m_scrollView:setContentSize(cc.size(self.m_infoList:getContentSize().width,curY))
    self.m_scrollView:setContentOffset(cc.p(0, self.m_infoList:getContentSize().height - curY))

    local sv_csize=self.m_scrollView:getContentSize()
    local sv_coffset=self.m_scrollView:getContentOffset()
    Dprint("AllRankListPopUpView:refresh(), sv_csize=", sv_csize.width, ", ", sv_csize.height, ", sv_coffset=", sv_coffset.x, ", ", sv_coffset.y)

    return --??c里到这里终结咯？
    
    -- int totalH = self.m_infoList:getContentSize().height
    -- int start = (totalH-750)/2
    -- if (CCCommonUtilsForLua:isIosAndroidPad())
    -- {
    --     start = (totalH-1850)/2
    -- }
    -- if(GlobalData:shared():analyticID == "AppStore" || GlobalData:shared():analyticID == "market_global"){
    --     addIosShowBtn()
    --     local bg = AllRankListCell:create(3)
    --     self.m_infoList:addChild(bg)
    --     int h = cc.Director:sharedDirector():getIFWinSize().height
    --     int totalH = h - 80
    --     int upAndDowH = totalH >= 900 ? 852 : 852 - 80
    --     if (CCCommonUtilsForLua:isIosAndroidPad())
    --     {
    --         bg:setScale(2.2f)
    --         int totalH = h - 154
    --         upAndDowH = totalH >= 900 ? 2048 : 2048 - 154
    --     }
    --     int dy = totalH - upAndDowH
    --     self.m_IOSNode:setPositionY(self.m_IOSNode:getPositionY() - dy / 2)
    --     bg:setPositionY(dy / 2)
    --     if (CCCommonUtilsForLua:isIosAndroidPad())
    --     {
    --          bg:setPosition(cc.p(100,100))
    --     }
    -- }else{
    --     self.m_IOSNode:setVisible(false)
    --     local bg = AllRankListCell:create(2)
    --     self.m_infoList:addChild(bg)
        
    --     bg:setPositionY(start)
    
    --     local bg1 = AllRankListCell:create(1)
    --     self.m_infoList:addChild(bg1)
    --     bg1:setPositionY(305+start)
        
    --     if (CCCommonUtilsForLua:isIosAndroidPad())
    --     {
    --         bg:setScale(2.2f)
    --         bg1:setScale(2.2f)
    --         bg1:setPositionY(305*2.2+start)
    --     }
    -- }
end

function AllRankListPopUpView:addIosShowBtn()
    self.m_IOSNode:setVisible(true)
end

function AllRankListPopUpView:onGameCenterClick(pSender, pCCControlEvent)
    local gd = GlobalData:call("shared")
    if (gd:getProperty("analyticID") == "market_global") then
        AchievementController:call("doOpenGooglePlay")
        return
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("IOS:login_Platform"), "name")
    LuaController:call("openPopViewInLua", dict)

    --在c里的的代码已经有platform判断，下面保留备份。
    -- local pf = cc.Application:getInstance():getTargetPlatform()
    -- if (pf == cc.PLATFORM_OS_IPHONE or pf == cc.PLATFORM_OS_IPAD) then
    --     -- PlatformUtilies:login_Platform(0)
    -- end
end

function AllRankListPopUpView:onEnter()
    self.m_scrollView:setTouchEnabled(false)
    self.m_scrollView:setTouchEnabled(true)
end

function AllRankListPopUpView:onExit()
end
return AllRankListPopUpView
