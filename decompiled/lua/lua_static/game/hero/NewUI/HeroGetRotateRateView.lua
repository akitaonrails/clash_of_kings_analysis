local HeroGetRotateRateView = class("HeroGetRotateRateView", function()
        return PopupBaseView:create()
    end
)

local HeroEffectSX_Cell_Width = 600
local HeroEffectSX_Cell_Height = 35
------------------------------------------ HeroGetRotateRateCell Start --------------------------------------------
local HeroGetRotateRateCell = class("HeroGetRotateRateCell", function()
    return cc.Node:create()
end)

function HeroGetRotateRateCell:create(itemId, num, rate, quality)
    local ret = HeroGetRotateRateCell.new()
    if ret:init(itemId, num, rate, quality) == false then
        return nil
    end
    return ret
end

function HeroGetRotateRateCell:init(itemId, num, rate, quality)
    --初始化界面
    self:setContentSize(CCSizeMake(HeroEffectSX_Cell_Width, HeroEffectSX_Cell_Height))
    self:addCellLine()

    local toolInfo = ToolController:call("getToolInfoForLua", atoi(itemId))
    if not toolInfo then  return false end
    local name = toolInfo:call("getName") .. "(" .. CC_CMDITOA(num) .. ")"
    local nameColor = CCCommonUtilsForLua:call("getItemColor", tonumber(quality)-1)


    local label1 = cc.Label:createWithSystemFont(name, "Helvetica", 18, cc.size(0.0,0))
    label1:setAnchorPoint(cc.p(0, 0.5))
    label1:setPosition(cc.p(0, HeroEffectSX_Cell_Height / 2))
    self:addChild(label1)
    label1:setColor(nameColor)

    local label2 = cc.Label:createWithSystemFont(rate, "Helvetica", 18, cc.size(0.0,0))
    label2:setAnchorPoint(cc.p(0, 0.5))
    label2:setPosition(cc.p(470, HeroEffectSX_Cell_Height/2))
    self:addChild(label2)
    label2:setColor(cc.c3b(22, 179, 1))
    return true
end

function HeroGetRotateRateCell:addCellLine()
    local line = CCLoadSprite:call("createScale9Sprite", "Items_tips33.png") 
    line:setContentSize(cc.size(1000,2)) 
    line:setOpacity(112)
    line:setAnchorPoint(0.5,0.5)
    line:setPosition(HeroEffectSX_Cell_Width / 2 - 68, 0)
    self:addChild(line)
end

------------------------------------------ HeroGetRotateRateCell End --------------------------------------------

------------------------------------------ HeroGetRotateRateView Start --------------------------------------------
function HeroGetRotateRateView:create(rotateId)
    local view = HeroGetRotateRateView.new()
    if view:initView(rotateId) == false then
        return nil
    end
    return view
end

function HeroGetRotateRateView:initView(rotateId)
    if self:init(true, 0) == false then
        MyPrint("HeroGetRotateRateView init error")
        return false
    end
    MyPrint("HeroGetRotateRateView init")
    self.m_rotateId = rotateId 
    self:setHDPanelFlag(true)
    
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/HeroXLPopUpViewForLua_v2.ccbi"

    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("HeroGetRotateRateView loadccb error")
        return false
    end

    self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    if self.m_bIsPad then
        nodeccb:setScale(2.0)
    else
        nodeccb:setScale(1.0)
    end
    self:setContentSize(getWinSize())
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

        MyPrint("NewHeroXLPopUpView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
  
    self.m_msgLabel:setString(getLang("101553"))

    --读取前台表
    local xmlData = CCCommonUtilsForLua:getGroupByKey("hero_roulette")
    self.m_data = {}
    
    local totalRate = 0
    local rates = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_rotateId, "rate")
    local items = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_rotateId, "item")
    local item_nums = CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_rotateId, "item_num")
    local rsolts = splitString(rates, ";")
    local isolts = splitString(items, ";")
    local nsolts = splitString(item_nums, ";")
    local qualityVec = splitString(CCCommonUtilsForLua:getPropByIdGroup("hero_roulette", self.m_rotateId, "quality"), ";")
    if #rsolts == #isolts and #isolts == #nsolts then
        local num  = #rsolts
        for index = 1, num do
            table.insert(self.m_data, { itemId = isolts[index], num = nsolts[index], rate = atoi(rsolts[index]), quality = qualityVec[index]})
            totalRate = totalRate + atoi(rsolts[index])
        end
    end

    --UI
    local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

        local cH = self.m_infoList:getContentSize().height
        local height = 0
        local mainNode = cc.Node:create();
        for i,v in ipairs(self.m_data) do
            local tmpStr = string.format('%.2f', v.rate * 100 / totalRate)..'%'
            local cell = HeroGetRotateRateCell:create(v.itemId, v.num, tmpStr, v.quality)
            if cell then
                mainNode:addChild(cell)
                height = height + HeroEffectSX_Cell_Height
                cell:setPosition(cc.p(0, 0 - height))
            end
        end
        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        scrollView:setContentSize(CCSize(HeroEffectSX_Cell_Width,height))
        scrollView:setContentOffset(CCPoint(0, cH - height))
        self.m_infoList:addChild(scrollView);
    end
    return true
end

function HeroGetRotateRateView:onEnter()

end

function HeroGetRotateRateView:onExit()
end

function HeroGetRotateRateView:onTouchBegan(x, y)
    self.touchInX = x
    self.touchInY = y
    return true
end

function HeroGetRotateRateView:onTouchMoved(x, y)
end

function HeroGetRotateRateView:onTouchEnded(x, y)
    if touchInside(self.m_sprBg, self.touchInX, self.touchInY) == false then
        MyPrint("HeroGetRotateRateView:onTouchEnded not touchInside m_touchNode")
        self:call("closeSelf")
    end
end

return HeroGetRotateRateView