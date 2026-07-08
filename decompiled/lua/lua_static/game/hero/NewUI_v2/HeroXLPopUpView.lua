-- 【英雄类型属性列表】

local HeroXLPopUpView = class("HeroXLPopUpView", function()
        return PopupBaseView:create()
    end
)
HeroXLPopUpView.__index = HeroXLPopUpView

local HeroEffectSX_Cell_Width = 556
local HeroEffectSX_Cell_Height = 35
------------------------------------------ HeroEffectXLCell Start --------------------------------------------
local HeroEffectXLCell = class("HeroEffectXLCell", function()
    return cc.Node:create()
end)

function HeroEffectXLCell:create(title,num,isImportant)
    local ret = HeroEffectXLCell.new()
    if ret:init(title,num,isImportant) == false then
        return nil
    end
    return ret
end

function HeroEffectXLCell:init(title,num,isImportant)
    --初始化界面
    self.m_title = title
    self.m_num = num

    self:setContentSize(CCSizeMake(HeroEffectSX_Cell_Width, HeroEffectSX_Cell_Height))

    self:addCellLine()

    local nameColor = cc.c3b(184, 172, 132)
    if isImportant then
        nameColor = cc.c3b(236,220,170)
    end
 
    local label1 = cc.Label:createWithSystemFont(title, "Helvetica", 18, cc.size(0.0,0))
    label1:setAnchorPoint(cc.p(0, 0.5))
    label1:setPosition(cc.p(10, HeroEffectSX_Cell_Height / 2))
    self:addChild(label1)
    label1:setColor(nameColor)

    local label2 = cc.Label:createWithSystemFont(num, "Helvetica", 18, cc.size(0.0,0))
    label2:setAnchorPoint(cc.p(1, 0.5))
    label2:setPosition(cc.p(540, HeroEffectSX_Cell_Height/2))
    self:addChild(label2)
    label2:setColor(cc.c3b(132, 233, 170))
    return true


end

function HeroEffectXLCell:addCellLine()
    local line = CCLoadSprite:call("createScale9Sprite", "DEC_fengexian02.png") 
    line:setContentSize(cc.size(HeroEffectSX_Cell_Width,4)) 
    self:addChild(line)
    line:setOpacity(50)
    line:setAnchorPoint(0.5,0.5)
    --local winSize = cc.Director:getInstance():getIFWinSize()
    line:setPosition(cc.p(HeroEffectSX_Cell_Width/2,2))
end

------------------------------------------ HeroEffectXLCell End --------------------------------------------

------------------------------------------ HeroXLPopUpView Start --------------------------------------------

function HeroXLPopUpView:create(heroId, type)
    local view = HeroXLPopUpView.new()
    Drequire("game.hero.NewUI_v2.HeroXLPopUpView_ui"):create(view, 0)
    if view:initView(heroId, type) == false then
        return nil
    end
    return view
end

function HeroXLPopUpView:initView(heroId, type)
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

        MyPrint("HeroXLPopUpView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
    self.m_heroId = heroId
    if type == 0 then
        self.ui.m_msgLabel:setString(getLang("169776"))
    else
        self.ui.m_msgLabel:setString(getLang("169886"))
    end
    --读取前台表
    local xmlData = CCCommonUtilsForLua:getGroupByKey("general_random_effect")
    self.m_dataList = {}
    local m_totalRate = 0
    for k,v in pairs(xmlData) do
        if tonumber(v.general_id) == tonumber(self.m_heroId) then
            local isImportant1 = false
            if v.good and v.good == "1" then
                isImportant1 = true
            end
            table.insert(self.m_dataList,{name = getLang(v.name), itemId = k, max = v.max, show = v.show ,buff = v.buff, isImportant = isImportant1, rate = v.rate })

            m_totalRate = m_totalRate + tonumber(v.rate)
        end
    end

    function sortByOrder(a, b)
        if a.isImportant and b.isImportant == false then
            return true
        elseif a.isImportant and b.isImportant then
            if a.itemId < b.itemId then
                return true
            end
        elseif a.isImportant == false and b.isImportantthen then
            return false
        elseif a.isImportant == false and b.isImportant == false then
            if a.itemId < b.itemId then
                return true
            end
        end
        return false
    end

    function sortById( a, b )
        return tonumber(a.itemId) < tonumber(b.itemId)
    end

    table.sort(self.m_dataList, sortByOrder)
    --UI
    local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.ui.m_infoList:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

        local cH = self.ui.m_infoList:getContentSize().height
        local height = 0
        local mainNode = cc.Node:create();
        for i,v in ipairs(self.m_dataList) do
            --name
            local nameStr = v.name
            if type == 0 then
                --num
                local num = v.max
                local show = v.show
                local buff = v.buff
                if tonumber(num) ~= 0 then
                    local temp=math.mod(num,1)
                    if temp>0 then
                        num = string.format("%.1f",num)
                    end                
                    tmpStr = ""
                    if buff == "1" then
                        tmpStr = "-"..tostring(num)
                    elseif buff == "2" then
                        tmpStr = "+"..tostring(num)
                    else
                        tmpStr = tostring(num)
                    end
                    if show == "0" then
                        tmpStr = tmpStr.."%"
                    end
                    local cell = HeroEffectXLCell:create(nameStr,tmpStr,v.isImportant)
                    if cell then
                        mainNode:addChild(cell)
                        height = height + HeroEffectSX_Cell_Height
                        cell:setPosition(cc.p(0, 0 - height))
                    end
                end
            else
                local tmpStr = string.format('%.1f', v.rate * 100 / m_totalRate)..'%'
                local cell = HeroEffectXLCell:create(nameStr,tmpStr,v.isImportant)
                if cell then
                    mainNode:addChild(cell)
                    height = height + HeroEffectSX_Cell_Height
                    cell:setPosition(cc.p(0, 0 - height))
                end
            end
        end
        scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        scrollView:setContentSize(CCSize(HeroEffectSX_Cell_Width,height))
        scrollView:setContentOffset(CCPoint(0, cH - height))
        self.ui.m_infoList:addChild(scrollView);
    end
    return true
end

function HeroXLPopUpView:onEnter()

end

function HeroXLPopUpView:onExit()
end

function HeroXLPopUpView:onTouchBegan(x, y)
    self.touchInX = x
    self.touchInY = y
    return true
end

function HeroXLPopUpView:onTouchMoved(x, y)
end

function HeroXLPopUpView:onTouchEnded(x, y)
    if touchInside(self.ui.m_sprBg, self.touchInX, self.touchInY) == false then
        self:call("closeSelf")
    end
end

return HeroXLPopUpView







