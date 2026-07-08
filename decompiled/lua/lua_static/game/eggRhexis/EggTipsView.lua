EggTipsView = class("EggTipsView", function()
        return PopupBaseView:create()
    end
)
EggTipsView.__index = EggTipsView

local Cell_Width = 540
local Cell_Height = 100
local cellAllHeight = 0
local deltaCellHeight = 10
------------------------------------------ EggBigCell Start --------------------------------------------
local EggBigCell = class("EggBigCell", function()
    return cc.Layer:create()
end)

function EggBigCell:create(data1,data2,data3)
    local ret = EggBigCell.new()
    if ret:init(data1,data2,data3) == false then
        return nil
    end
    return ret
end

function EggBigCell:init(data1,data2,data3)
    --初始化界面
    --MyPrint("cjy data1",data1,data2,data3)
    for i = 1,3 do
        if i == 1 then
            self:addCellTitle(getLang("175433"))	--175433=活动结束后,单服排名1~10的玩家,将获得:
        elseif i == 2 then
            self:addCellTitle(getLang("175434"))	--175434=活动结束后,单服排名11~30的玩家,将获得:
        elseif i == 3 then
            self:addCellTitle(getLang("175435"))	--175435=活动结束后,全服排名1~10的玩家,将获得:
        end
		
        local data = nil
        if i == 1 then
            data = data1
        elseif i == 2 then
            data = data2
        elseif i == 3 then
            data = data3
        end

        local bgSpr = CCLoadSprite:call("createScale9Sprite","bg_grey.png");
        -- bgSpr:setContentSize(cc.size(550,109))
        bgSpr:setAnchorPoint(cc.p(0,1))
        bgSpr:setPosition(cc.p(0, 0 - cellAllHeight + deltaCellHeight*0.5))
        self:addChild(bgSpr)

        local dataList = string.split(data,"|")
        for i,v in ipairs(dataList) do--"104037,3"
            local num = string.split(v,";")[2]
            local id = string.split(v,";")[1]
            if id and num then
                self:addcellContent(id,num)
            end
        end
        bgSpr:setContentSize(cc.size(550, Cell_Height * #dataList + deltaCellHeight))
        

        cellAllHeight = cellAllHeight + deltaCellHeight
    end
    -- cellAllHeight = cellAllHeight + deltaCellHeight * 6
    --self:addContentEnd(getLang("140502" , ActivityController.getInstance():getProperty("EggScoreQingtong") , ActivityController.getInstance():getProperty("EggScoreBaiyin") , ActivityController.getInstance():getProperty("EggScoreHuangjin")))
    self:setContentSize(CCSizeMake(Cell_Width, cellAllHeight))

    return true
end

function EggBigCell:addContentEnd(title )
    local label1 = cc.Label:createWithSystemFont(title, "Helvetica", 18, cc.size(Cell_Width,0))
    label1:setColor(cc.c3b(50, 30, 2))
    label1:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    label1:setAnchorPoint(cc.p(0.5, 0.5))
    label1:setPositionX(555 / 2)
    label1:setPositionY(-cellAllHeight - label1:getContentSize().height / 2)
    self:addChild(label1)
    cellAllHeight = cellAllHeight + label1:getContentSize().height + deltaCellHeight
end
function EggBigCell:addcellContent( id,num )
    local cellNode = cc.Node:create()
    -- local bgSpr = CCLoadSprite:call("createScale9Sprite","bg_grey.png");
    -- bgSpr:setContentSize(cc.size(550,109))
    -- bgSpr:setAnchorPoint(cc.p(0,0.5))
    -- cellNode:addChild(bgSpr)
    local iconBg = CCLoadSprite:call("createSprite","icon_kuang.png")
    iconBg:setPositionX(10)
    iconBg:setScale(0.8)
    iconBg:setAnchorPoint(cc.p(0,0.5))
    cellNode:addChild(iconBg)
    local iconNode = cc.Node:create()
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(id), iconNode, CCSizeMake(70, 70))
    iconNode:setPosition(cc.p(iconBg:getContentSize().width * 0.8 / 2 + 10,0))
    cellNode:addChild(iconNode)
    self:addChild(cellNode)
    local label1 = cc.Label:createWithSystemFont("x"..tostring(num), "Helvetica", 18, cc.size(0,0))
    label1:setAnchorPoint(cc.p(1,0.5))
    label1:setColor(cc.c3b(84, 50, 3))
    label1:setPositionX(530)
    cellNode:addChild(label1)
    cellNode:setPositionY(-cellAllHeight - Cell_Height / 2 )
    local itemName = CCCommonUtilsForLua:call("getNameById", tostring(id))
    local label2 = cc.Label:createWithSystemFont(itemName, "Helvetica", 18, cc.size(0,0))
    label2:setAnchorPoint(cc.p(0,0.5))
    label2:setColor(cc.c3b(84, 50, 3))
    label2:setPositionX(120)
    cellNode:addChild(label2)
    cellNode:setPositionY(-cellAllHeight - Cell_Height / 2 )

    -- cellAllHeight = cellAllHeight +  Cell_Height + deltaCellHeight
    cellAllHeight = cellAllHeight +  Cell_Height

end
function EggBigCell:addCellTitle(title)
    local label1 = cc.Label:createWithSystemFont(title, "Helvetica", 18, cc.size(Cell_Width,0))
    label1:setColor(cc.c3b(84, 50, 3))
    label1:setAnchorPoint(cc.p(0, 0.5))
    label1:setPositionX(20)
    label1:setPositionY(-cellAllHeight - label1:getContentSize().height / 2)
    self:addChild(label1)
    cellAllHeight = cellAllHeight + label1:getContentSize().height + deltaCellHeight
end

------------------------------------------ EggBigCell End --------------------------------------------

------------------------------------------ EggTipsView Start --------------------------------------------

function EggTipsView:create()
    local view = EggTipsView.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function EggTipsView:initView()
    if self:init(true, 0) == false then
        MyPrint("EggTipsView init error")
        return false
    end
    MyPrint("EggTipsView init")
    self:setHDPanelFlag(true)
    
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/GoldBoxTipsViewForLua.ccbi"

    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("EggTipsView loadccb error")
        return false
    end

    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    if self.m_bIsPad then
        nodeccb:setScale(2.0)
    else
        nodeccb:setScale(1.0)
    end
    self:setContentSize(cc.Director:getInstance():getIFWinSize())
    self:addChild(nodeccb)

    self.ccbNode = nodeccb
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self.ccbNode:registerScriptHandler(onNodeEvent)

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
        touchif:comFunc("setTouchEnabled", dic1)

        --MyPrint("EggTipsView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    self.m_titleLabel:setString(getLang("140475"))
	
    --读取前台表
    local xmlData = CCCommonUtilsForLua:getGroupByKey("golden_egg")
    self.m_rewardType1 = nil
    self.m_rewardType2 = nil
    self.m_rewardType3 = nil
    for k,v in pairs(xmlData) do
        if tonumber(v.index) == 1 then
            self.m_rewardType1 = v.rewardtype1
            self.m_rewardType2 = v.rewardtype2
            self.m_rewardType3 = v.rewardtype3
            --MyPrint("cjy rewardtype ",self.m_rewardType1,self.m_rewardType2,self.m_rewardType3)
            break
        end
    end
    --UI
    local scrollView = cc.ScrollView:create()
    if scrollView ~= nil and self.m_rewardType1 ~= nil and self.m_rewardType2 ~= nil and self.m_rewardType3 ~= nil then
        scrollView:setViewSize(self.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

        local cH = self.m_infoList:getContentSize().height
        local height = 0
        local mainNode = cc.Node:create();
        local cell = EggBigCell:create(self.m_rewardType1,self.m_rewardType2,self.m_rewardType3)
        if cell then
            mainNode:addChild(cell)
            height = height + cellAllHeight
            cell:setPosition(cc.p(0, 0))
        end
        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        scrollView:setContentSize(CCSize(Cell_Width,height))
        scrollView:setContentOffset(CCPoint(0, cH - height))
        self.m_infoList:addChild(scrollView);
    end
    return true
end

function EggTipsView:onEnter()

end

function EggTipsView:onExit()
end

function EggTipsView:onTouchBegan(x, y)
    return true
end

function EggTipsView:onTouchMoved(x, y)
end

function EggTipsView:onTouchEnded(x, y)
    if touchInside(self.m_touchNode, x, y) == false then
        --MyPrint("EggTipsView:onTouchEnded not touchInside m_touchNode")
        self:call("closeSelf")
    end
end

return EggTipsView







