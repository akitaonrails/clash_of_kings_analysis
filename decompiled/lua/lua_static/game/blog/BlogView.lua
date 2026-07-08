local HeroManager = require("game.blog.BlogManager")

BlogView = class("BlogView", cc.Layer)
BlogView.__index = BlogView

local Blog_InsideCell_Height = 20 --cell内容间距
local Blog_Cell_Width = 0 --cell宽
local Blog_Left_Length = 40 --边距
local Blog_NextBtn_Height = 100 --按钮高度

local LOG_BLOG_Time = "logBlogTime" --博客打点时间
local logBlogCount_From_FirstPop = "logBlogCount_From_FirstPop" --首弹打点

-- 超链接跳转类型
HyperType = 
{
    HyperTypeActivity = 1, -- 活动
    HyperTypeBuilding = 2, -- 建筑
    HyperTypeWorldCoord = 3, -- 坐标
    HyperTypeBag = 4, -- 背包
    HyperTypeLiBao = 5, -- 礼包
    HyperTypeYueKa =6, -- 月卡
    HyperTypeWeb = 7, -- 外部链接
}
-- <h 黄金宝箱活动@1;57153;hyperJump>
-- <h 升级医院@2;411000;hyperJump>
-- <h 100,100坐标@3;100,100;hyperJump>
-- <h 背包跳转@4;hyperJump>
-- <h 礼包详情@5;hyperJump>
-- <h 月卡详情@6;hyperJump>
-- <h 斗鱼直播@7;https://www.douyu.com/827909;hyperJump>

------------------------------------------ BlogCell Start --------------------------------------------
local BlogCell = class("BlogCell", function()
    return cc.Layer:create()
end)

function BlogCell:create(cellId)
    local ret = BlogCell.new()
    if ret:init(cellId) == false then
        return nil
    end
    return ret
end

function BlogCell:init(cellId)
    --初始化界面
    MyPrint("BlogCell init start")
    self.m_contentWidth = cc.Director:getInstance():getIFWinSize().width - Blog_Left_Length * 2
    MyPrint("m_contentWidth: "..self.m_contentWidth)

    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)

    self.m_cellId = cellId
    self.m_cellInfo = BlogManager.BlogInfo[self.m_cellId]
    if nil == self.m_cellInfo then
        MyPrint("BlogManager.BlogInfo "..self.m_cellId.." is null")
        return
    end

    self.m_contentNode = cc.Node:create()
    self.m_cellHeight = 0
    self:addChild(self.m_contentNode)
    self:setData()

    return true
end

function BlogCell:setData()
    MyPrint("BlogCell setData start "..self.m_cellId)
    local text_isRight = false
    local langCode = CCCommonUtilsForLua:call("getLanguage") 
    if "fa" == langCode or "ar" == langCode then
        text_isRight = true
    end

    if self.m_cellInfo.createTime and self.m_cellInfo.title and self.m_cellInfo.content then
        --date
        local dateLabel = IFHyperlinkText:call("create","<c ffeadbff>"..self.m_cellInfo.createTime,cc.size(Blog_Cell_Width,0), false, text_isRight)
        dateLabel:setAnchorPoint(cc.p(0,1))
        dateLabel:setPositionY(-Blog_InsideCell_Height)
        self.m_contentNode:addChild(dateLabel)
        self.m_cellHeight = self.m_cellHeight + dateLabel:getContentSize().height + Blog_InsideCell_Height

        --title
        local titleLabel = IFHyperlinkText:call("create","<c ffeadbff>"..self.m_cellInfo.title,cc.size(Blog_Cell_Width,0), false, text_isRight)
        titleLabel:setAnchorPoint(cc.p(0,1))
        titleLabel:setPositionY(dateLabel:getPositionY() - dateLabel:getContentSize().height - Blog_InsideCell_Height)
        self.m_contentNode:addChild(titleLabel)
        self.m_cellHeight = self.m_cellHeight + titleLabel:getContentSize().height + Blog_InsideCell_Height
        MyPrint("titleLabel:getContentSize().height: "..titleLabel:getContentSize().height)


        --动态资源下载好显示图片 blog里面有图片不显示默认图片
        local icon 
        local i, j = string.find(self.m_cellInfo.content, "^<p%s.+%.png>")
        local match = (i and j ) and i < j or false
        if not match then
            local fileName = self.m_cellInfo.isUpdate and "upgrade_news.png" or "kingdom_news_pic.png"
            icon = CCLoadSprite:createSprite(fileName)
            icon:setAnchorPoint(cc.p(0,1))
            icon:setPositionX(-11)
            icon:setPositionY(titleLabel:getPositionY() - titleLabel:getContentSize().height - Blog_InsideCell_Height)
            self.m_contentNode:addChild(icon)
            self.m_cellHeight = self.m_cellHeight + icon:getContentSize().height + Blog_InsideCell_Height
        end

        --content
        -- local contentLabel = IFHyperlinkText:call("create","<s 25>这是一个普通文本,欢迎<c 00ff00ff><c ffffffff>来到游戏。<h 超链接@stringParamTest><n><p The-fountain_tupian.png><n><c ff000088>红颜色半透明来了<c 0000ffff><c ffffffff>恢复颜色<s 25>25号字大不大?大不大<s 14>不大真不大<n>强制换个行",cc.size(Blog_Cell_Width,0))
        local contentLabel = IFHyperlinkText:call("create","<c ffeadbff>"..self.m_cellInfo.content,cc.size(Blog_Cell_Width,0), false, text_isRight)
        contentLabel:setAnchorPoint(cc.p(0,1))
        local lastY = icon and icon:getPositionY() or titleLabel:getPositionY()
        local lastHeight = icon and icon:getContentSize().height or titleLabel:getContentSize().height
        contentLabel:setPositionY(lastY - lastHeight - Blog_InsideCell_Height)
        self.m_contentNode:addChild(contentLabel)
        self.m_cellHeight = self.m_cellHeight + contentLabel:getContentSize().height + Blog_InsideCell_Height
        MyPrint("contentLabel:getContentSize().height: "..contentLabel:getContentSize().height)   

        --落款
        local donwLabel = cc.Label:createWithSystemFont(getLang("168105"), "Helvetica", 24, cc.size(0.0,0))        
        donwLabel:setPosition(cc.p(640 - Blog_Left_Length * 2,contentLabel:getPositionY() - contentLabel:getContentSize().height - Blog_InsideCell_Height * 3))
        donwLabel:setAnchorPoint(cc.p(1, 1))
        donwLabel:setSystemFontSize(24)
        donwLabel:setColor(cc.c3b(117,101,75))
        donwLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_RIGHT)
        donwLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
        donwLabel:setDimensions(0, 0)
        self.m_contentNode:addChild(donwLabel)
        self.m_cellHeight = self.m_cellHeight + donwLabel:getContentSize().height + Blog_InsideCell_Height
        MyPrint("donwLabel:getContentSize().height: "..donwLabel:getContentSize().height)     
--[[
jumpProject：跳转项目1：礼包，2：道具，3：活动，4：建筑，5：网页（）
jumpId：跳转ID，没有为空
propId:道具ID，没有为空
title:"",content="",pf="",country="",serverid="",deviceid="",startTime="",endTim="",isTop="",isbutto="1：true/0：false",jumpProject="1/2/3/4/5",jumpId="123|456|789|",propId="123|456|789"
--]]    
       
        local isShowButton = self.m_cellInfo.isbutton
        --按钮
        if isShowButton and tonumber(isShowButton) == 1 then
            local jumpType = tonumber(self.m_cellInfo.jumpProject)          
            local jumpIds = string.split(self.m_cellInfo.jumpId,"|")
            local m_pButton = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'BTN_lvanniu.png'))
            m_pButton:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "BTN_lvanniu.png"), CCControlStateHighlighted)
            m_pButton:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "BTN_huianniu.png"), CCControlStateDisabled)
            m_pButton:setPosition(cc.p(Blog_Left_Length * 2,contentLabel:getPositionY() - contentLabel:getContentSize().height - Blog_InsideCell_Height * 3))
            CCCommonUtilsForLua:call('setButtonTitle', m_pButton, _lang('106228'))
            m_pButton:setPreferredSize(CCSize(160, 50))
            m_pButton:setAnchorPoint(cc.p(0.5, 1))
            if #jumpIds > 0 then
                m_pButton:addHandleOfControlEvent(function(...) self:onBtnClickGoTo(jumpType,jumpIds) end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
            end
            self.m_contentNode:addChild(m_pButton)
        end

        --bottomLineSpr
        local bottomLineSpr = CCLoadSprite:createSprite("Items_tips33.png")
        bottomLineSpr:setScaleX(Blog_Cell_Width / bottomLineSpr:getContentSize().width)
        bottomLineSpr:setAnchorPoint(cc.p(0,1))
        bottomLineSpr:setPositionY(donwLabel:getPositionY() - donwLabel:getContentSize().height - Blog_InsideCell_Height * 3)
        self.m_contentNode:addChild(bottomLineSpr)
        self.m_cellHeight = self.m_cellHeight + bottomLineSpr:getContentSize().height + Blog_InsideCell_Height
         
        self.m_contentNode:setPosition(cc.p(Blog_Left_Length,0))           
        self:setContentSize(cc.size(Blog_Cell_Width,self.m_cellHeight + Blog_InsideCell_Height ))

        --注册跳转
        local function onRegisterHyper(rf)
            self:onClickHyper(rf)
        end
        local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
        contentLabel:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
    else 
        MyPrint("blogcell info erro")
        return false
    end
    
    --回调
    -- local function onGetHyperLinkMsgBegan( str )
    --     MyPrint("onGetHyperLinkMsgBegan", str)
    --     -- self:openPageBuyStr(str)
    -- end
    -- local handlerSetHyperlink = self:registerHandler(onGetHyperLinkMsgBegan)
    -- MyPrint("handlerSetHyperlink: ", handlerSetHyperlink)
    -- IFHyperlinkText:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
    
end

function BlogCell:onBtnClickGoTo(jumpType, jumpIds)
    --跳转项目1：礼包，2：道具，3：活动，4：建筑，5：网页
    if jumpType == 1 then
        --礼包   
        local libaoIds = jumpIds --{"762570","762570","762570"}
        LiBaoController.getInstance():getLiBaoViewByIds(libaoIds)

    elseif jumpType == 2 then
        -- 道具获取途径
        local propId = tonumber(jumpIds[1])
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:call("addPopupView", ItemGetMethodView:create(propId))
    elseif jumpType == 3 then
        --活动 
        local propId = jumpIds[1]
        if ActivityController.getInstance():isActivityOpen(propId) then
            ActivityController.getInstance():shouActUIById(propId)
        else
            --活动未开启
            LuaController:flyHint("", "", getLang("168108"))
        end
    elseif jumpType == 4 then
        --建筑
        local propId = tonumber(jumpIds[1])
        PopupViewController:call("removeAllPopupView")
        FunBuildController:call("moveToBuildByBuildType", propId)
    elseif jumpType == 5 then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
        return --策划需求更改，暂时不做
    else
        return    
    end
    
end

function BlogCell:onClickHyper( rf )
    -- GameController:call("goTurntoUrl", rf)
    local hyperTbl = string.split(rf , ";")
    if not hyperTbl or #hyperTbl < 2 or not hyperTbl[1] or not hyperTbl[2] then
        if hyperTbl and #hyperTbl == 1 and string.find(hyperTbl[1], "http") then
            GameController:call("goTurntoUrl",hyperTbl[1])
        else
            MyPrint("onClickHyper info error" .. rf)
        end
        return
    end

    local hyperType = tonumber(hyperTbl[1])
    if hyperType == HyperType.HyperTypeActivity then 
        local obj = ActivityController:call("getInstance"):call("getActObj", tostring(hyperTbl[2]))
        if obj then
            -- 数据
            local activityData = ActivityController:call("getInstance"):call("getSortedActivityIds")
            activityData = arrayToLuaTable(activityData)
            -- 获取活动的详细信息 请求后台
            ActivityController:call("getInstance"):call("getActivityDetailInfo")
            if (not activityData) then
                return
            end
            PopupViewController:call("removeAllPopupView")
            ActivityController.getInstance():shouActUIById(tostring(hyperTbl[2]))
        end
    elseif hyperType == HyperType.HyperTypeBuilding then
        local currentSceneId = SceneController:call("getCurrentSceneId")
        if currentSceneId ~= SCENE_ID_MAIN then
            local world = WorldMapView:call("instance")
            if world then
                world:call("leaveWorld")
            else 
                SceneController:call("gotoScene", SCENE_ID_MAIN)
            end
        else
            PopupViewController:call("removeAllPopupView")
            CCCommonUtilsForLua.jumpToTarget(1, tonumber(hyperTbl[2]))
        end
    elseif hyperType == HyperType.HyperTypeWorldCoord then
        local posTbl = string.split(hyperTbl[2] , ",")
        if posTbl and #posTbl == 2 and posTbl[1] and posTbl[2] then
            local point = cc.p(posTbl[1] , posTbl[2])
            if SceneController:call("getCurrentSceneId") == 11 then
                WorldMapView:call("gotoTilePoint", point)
            else
                local posIndex = WorldController:call("getIndexByPoint", point)
                SceneController:call("gotoScene", 11, false, true, tonumber(posIndex))
            end
            PopupViewController:call("forceClearAll", true)
        end
    elseif hyperType == HyperType.HyperTypeBag then
        PopupViewController:call("removeAllPopupView")
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("StoreView"), "name")
        LuaController:call("openPopViewInLua", dict)
    elseif hyperType == HyperType.HyperTypeLiBao then
        PopupViewController:call("removeAllPopupView")
        LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
    elseif hyperType == HyperType.HyperTypeYueKa then
        PopupViewController:call("removeAllPopupView")
        CCCommonUtilsForLua.jumpToTarget(gtblGoType.integrateMainView_MonthCard)
    elseif hyperType == HyperType.HyperTypeWeb then
        --外部网页链接
        if string.find(hyperTbl[2],"http") then
            GameController:call("goTurntoUrl", hyperTbl[2])
            return
        end
    else
        MyPrint("onClickHyper type error " .. hyperType)
    end

end
function BlogCell:openPageBuyStr( str )
    if str == "kingdomthrone" then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("KingThroneNewActView"), "name")
        LuaController:call("openPopViewInLua", dict)
    elseif str == "dragon" then

    end
end

function BlogCell:onTouchBegan(x, y)
    
    return false
end

function BlogCell:onTouchMoved(x, y)
end

function BlogCell:onTouchEnded(x, y)

end

------------------------------------------ BlogCell End --------------------------------------------

------------------------------------------ BlogView Start --------------------------------------------

function BlogView:create(firstPopup,viewSize)
    local view = BlogView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"BlogView.ccbi",0,viewSize,true,{"onClickShowUpdate"})
    if view:initView(firstPopup,viewSize) == false then
        return nil
    end
    return view
end

function BlogView:initView(firstPopup,viewSize)
    MyPrint("BlogView init succese!")

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)

    firstPopup = firstPopup or false
    
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)

    local addHeight = viewSize.height - self.ui.m_listQuest:getContentSize().height
    self.ui.m_listQuest:setPositionY(self.ui.m_listQuest:getPositionY() - addHeight/2)
    self.ui.m_listQuest:setContentSize(cc.size(self.ui.m_listQuest:getContentSize().width, self.ui.m_listQuest:getContentSize().height + addHeight))
    self.ui.node_button:setPositionY(self.ui.node_button:getPositionY() - addHeight/2)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.node_button:setPositionY(self.ui.node_button:getPositionY() + Cocos_iPhoneXBottomSpace)
    end

    Blog_Cell_Width = self.ui.m_listQuest:getContentSize().width - Blog_Left_Length * 2
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        MyPrint("BlogView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
        touchif:comFunc("setTouchEnabled", dic1)
    end

    -- local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    -- layer:setPositionY(-addHeight)
    -- self:addChild(layer,-999)
    addWrapSprite(self.ui.node_blogBg, "technology_09.png", viewSize.height)
    local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.ui.m_listQuest:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.ui.m_listQuest:addChild(scrollView);
        local function scrollViewDidScroll( view )
            return self:scrollViewDidScroll(view)
        end
        scrollView:setDelegate()
        scrollView:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)

    end
    self.scrollView = scrollView
    self.scrollView:setTouchEnabled(true)
   
    self.m_pageHeightSum = 7 --翻页选择
    self.m_nowPage = 1;
    self.m_maxPage = 1;
    self.ui.node_button:setVisible(false)
    self.ui.txt_pageLeft:setString(getLang("168100"))
    self.ui.txt_pageRight:setString(getLang("168101"))
    
    self.ui.m_showUpdateLabel:setString(getLang("52034808")) -- 52034808=只显示更新公告
    local size = self.ui.m_showUpdateLabel:getContentSize()
    self.ui.m_selectNode:setPositionX(200-size.width-30)

    if firstPopup then
        self:refreshView()
        --首弹打点
        local now = GlobalData:call("getTimeStamp")
    else
        BlogManager.getBlogInfo()
    end

    return true
end

function BlogView:onRightClick( )
    self.m_nowPage = self.m_nowPage + 1
    self.m_nowPage = math.min(self.m_nowPage,self.m_maxPage)
    CCSafeNotificationCenter:call("postNotification", "blogView_refresh")
    MyPrint("blogview nowpage is "..self.m_nowPage)
end

function BlogView:onLeftClick( )
    self.m_nowPage = self.m_nowPage - 1
    self.m_nowPage = math.max(0,self.m_nowPage)
    CCSafeNotificationCenter:call("postNotification", "blogView_refresh")
    MyPrint("blogview nowpage is "..self.m_nowPage)
end

function BlogView:refreshView(onlyShowUpdate)
    if BlogManager.BlogInfo == nil then
        MyPrint("BlogView BlogInfo is null")
        return 
    end

    cc.UserDefault:getInstance():setStringForKey("blogPreTime", tostring(BlogManager.createTime))
    cc.UserDefault:getInstance():flush()
    self.m_maxPage = math.ceil(#BlogManager.BlogInfo / self.m_pageHeightSum)
    self.ui.txt_pageNum:setString(getLang("168102",self.m_nowPage))--nowpage
    self.ui.btn_right:setEnabled(true)
    self.ui.btn_left:setEnabled(true)
    if self.m_nowPage == self.m_maxPage then
        self.ui.btn_right:setEnabled(false)
    end
    if self.m_nowPage == 1 then
        self.ui.btn_left:setEnabled(false)
    end

    if self.scrollView ~= nil then
        self.scrollView:getContainer():removeAllChildren()
        local cH = self.ui.m_listQuest:getContentSize().height
        local height = 0
        local mainNode = cc.Node:create();
        local onlyShowUpdate = self.ui.m_showUpdateSpr:isVisible()
        for i,v in ipairs(BlogManager.BlogInfo) do
            if not onlyShowUpdate or v.isUpdate then
                if (self.m_nowPage - 1) * self.m_pageHeightSum < i and self.m_nowPage * self.m_pageHeightSum >= i then
                    local cell = BlogCell:create(i)
                    if cell then
                        mainNode:addChild(cell)
                        cell:setPosition(cc.p(0, 0 - height - Blog_InsideCell_Height))
                        height = height + cell:getContentSize().height + Blog_InsideCell_Height * 3
                    end
                end
            end
        end
        height = height + Blog_NextBtn_Height
        self.scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        self.scrollView:setContentSize(cc.size(self.ui.m_listQuest:getContentSize().width,height))
        self.scrollView:setContentOffset(cc.p(0, cH - height))
    end
end

function BlogView:scrollViewDidScroll( view )
    local offY = self.scrollView:getContentOffset().y
    MyPrint("offY : "..offY)
    if offY >= -40 then
        self.ui.node_button:setVisible(true)
    else
        self.ui.node_button:setVisible(false)
    end
end

function BlogView:onEnter()
    MyPrint("BlogView:onEnter")
    local function onRefresh( ref )
        self:refreshView()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "blogView_refresh")
    MyPrint("BlogView:onEnter registerScriptObserver")

    --AdjustII:OpenKingdomBlog
    -- sendAdjustStatistic("OpenKingdomBlog")
end

function BlogView:onExit()

    CCSafeNotificationCenter:unregisterScriptObserver(self, "blogView_refresh")

    --AdjustII:CloseKingdomBlog
    -- sendAdjustStatistic("CloseKingdomBlog")
end


function BlogView:onTouchBegan(x, y)
  
end

function BlogView:onTouchMoved(x, y)
end

function BlogView:onTouchEnded(x, y)
  
end

function BlogView:onTipBtnClick()
    LuaController:call("showFAQ","45251")
end

function BlogView:onClickShowUpdate()
    local newState = not self.ui.m_showUpdateSpr:isVisible()
    self.ui.m_showUpdateSpr:setVisible(newState)
    self:refreshView()
end

return BlogView







