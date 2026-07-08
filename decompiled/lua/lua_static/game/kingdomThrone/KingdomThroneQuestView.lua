KingdomThroneQuestView = class("KingdomThroneQuestView", function()
        return PopupBaseView:create()
    end
)
KingdomThroneQuestView.__index = KingdomThroneQuestView

local KingdomThroneQuestManager = require("game.kingdomThrone.KingdomThroneQuestManager")

local Quest_Cell_Height = 250

------------------------------------------ KingdomThroneQuestCell Start --------------------------------------------
local KingdomThroneQuestCell = class("KingdomThroneQuestCell", function()
    return cc.Layer:create()
end)

function KingdomThroneQuestCell:create(questId)
    local ret = KingdomThroneQuestCell.new()
    if ret:init(questId) == false then
        return nil
    end
    return ret
end

function KingdomThroneQuestCell:init(questId)
    --初始化界面
    MyPrint("KingdomThroneQuestCell init start")
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/KingdomThroneQuestCell.ccbi"
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/KingdomThroneQuestCell.ccbi"
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("KingdomThroneQuestCell loadccb error")
        return false
    end
    nodeccb:setScale(1.0)
    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)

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

    self.m_questId = questId
    self.m_oneQuestInfo = KingdomThroneQuestManager.QuestInfo[self.m_questId]
    self:setData()

    return true
end

function KingdomThroneQuestCell:setData()
    MyPrint("KingdomThroneQuestCell setData start "..self.m_questId)

    self.m_nameLabel:setString(getLang(self.m_oneQuestInfo.name))
    self.m_desLabel:setString(getLang(self.m_oneQuestInfo.describe))

    local iconColor = CCLoadSprite:createSprite("tool_4.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", iconColor, 125, true)
    iconColor:setAnchorPoint(CCPoint(0.5,0.5))
    self.m_questpic:addChild(iconColor)

    if self.m_oneQuestInfo.icon then
        local icon = CCLoadSprite:createSprite(self.m_oneQuestInfo.icon..".png")
        icon:setAnchorPoint(CCPoint(0.5,0.5))
        self.m_questpic:addChild(icon)
        CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 100, true)
    end

    if self.m_oneQuestInfo.currentCount and self.m_oneQuestInfo.maxCount then
        -- self.m_progress:setScaleX(tonumber(self.m_oneQuestInfo.currentCount) / tonumber(self.m_oneQuestInfo.maxCount))
        self.m_numLabel:setString(tostring(self.m_oneQuestInfo.currentCount).."/"..tostring(self.m_oneQuestInfo.maxCount))
    end
    self.m_protext:setAnchorPoint(CCPoint(1,0.5))
    self.m_protext:setVisible(true)
    -- self.m_protext:setString(tostring(self.m_oneQuestInfo.currentCount))
    -- self.m_protext:setPositionX(self.m_progress:getPositionX() + self.m_progress:getContentSize().width * self.m_progress:getScaleX())

    self.m_rewardVec = string.split(self.m_oneQuestInfo.reward,"|")--100;1000|200;2000|500;10000
    -- dump(self.m_rewardVec,"self.m_rewardVec: ")

    self.m_rewardCount = #self.m_rewardVec--奖励档位个数
    self.m_scaleDone = false
    self.m_scaleLengthTrue = 0
    local m_preLengthFalse = 0
    local m_preLengthTrue = 0

    for i=1,#self.m_rewardVec do
        local countLenghtTrue = tonumber(self.m_oneQuestInfo.maxCount) / self.m_rewardCount * i -- 80/3 = 27
        
        local tempRewardStr = self.m_rewardVec[i]--100;1000
        local tempRewardVec = string.split(tempRewardStr,";")--100;1000

        local tempNode = cc.Node:create()
        self.m_barNode:addChild(tempNode)
        tempNode:setPositionY(self.m_progress:getPositionY() - 7)
        tempNode:setPositionX(self.m_progress:getPositionX() + countLenghtTrue / tonumber(self.m_oneQuestInfo.maxCount) * self.m_progress:getContentSize().width)

        local iconLine = CCLoadSprite:createSprite("1_26.png")
        iconLine:setAnchorPoint(CCPoint(0.5,0))
        tempNode:addChild(iconLine)

        local iconArrow = CCLoadSprite:createSprite("01_23.png")
        iconArrow:setAnchorPoint(CCPoint(0.5,1))
        tempNode:addChild(iconArrow)

        local countLengthFalse = cc.LabelTTF:create(tostring(tempRewardVec[1]), "Arial", 18)
        countLengthFalse:setPositionY(iconLine:getContentSize().height + 10)
        tempNode:addChild(countLengthFalse)

        local rewardNum = cc.LabelTTF:create(tostring(tempRewardVec[2])..getLang("133114"), "Arial", 18)
        rewardNum:setPositionY(-iconArrow:getContentSize().height - 10)
        tempNode:addChild(rewardNum)
        rewardNum:setColor(cc.c3b(251, 212, 143))

        if self.m_scaleDone == false then
            --scale progress
            if tonumber(self.m_oneQuestInfo.currentCount) >= tonumber(tempRewardVec[1]) then
                self.m_scaleLengthTrue = countLenghtTrue
                m_preLengthFalse = tonumber(tempRewardVec[1])
                m_preLengthTrue = countLenghtTrue
            else
                local falseInsert = tonumber(self.m_oneQuestInfo.currentCount) - m_preLengthFalse --1
                local smallInsert = tonumber(tempRewardVec[1]) - m_preLengthFalse--2
                local trueInsert = countLenghtTrue - m_preLengthTrue --27
                self.m_scaleLengthTrue = self.m_scaleLengthTrue + 
                falseInsert / smallInsert * trueInsert -- 27/2 = 13.5

                self.m_scaleDone = true
                local finalScale = tonumber(self.m_scaleLengthTrue) / tonumber(self.m_oneQuestInfo.maxCount)
                if finalScale > 1 then
                    finalScale = 1
                elseif finalScale < 0 then
                    finalScale = 0
                end
                self.m_progress:setScaleX(finalScale)
            end          
        end               
    end  
    self.m_protext:setPositionX(self.m_progress:getPositionX() + self.m_progress:getContentSize().width * self.m_progress:getScaleX())
    self.m_protext:setString(tostring(self.m_oneQuestInfo.currentCount))      
end

function KingdomThroneQuestCell:onTouchBegan(x, y)
    
    return false
end

function KingdomThroneQuestCell:onTouchMoved(x, y)
end

function KingdomThroneQuestCell:onTouchEnded(x, y)

end

------------------------------------------ KingdomThroneQuestCell End --------------------------------------------

------------------------------------------ KingdomThroneQuestView Start --------------------------------------------

function KingdomThroneQuestView:create()
    local view = KingdomThroneQuestView.new()
    if view:initView() == false then
        return nil
    end
    return view
end

function KingdomThroneQuestView:initView()
    if self:init(true, 1) == false then
        MyPrint("KingdomThroneQuestView init error")
        return false
    end

    CCLoadSprite:call("loadDynamicResourceByName", "newHero")

    self:setHDPanelFlag(true)
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/KingdomThroneQuestView.ccbi"
    self.m_bIsPad = m_bIsPad
    if self.m_bIsPad then
        ccbiURL = "hdccbi/KingdomThroneQuestView.ccbi"
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("KingdomThroneQuestView loadccb error")
        return false
    end
    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)
    self.ccbNode = nodeccb

    local addHeight = self:call("getExtendHeight")
    self.m_listQuest:setPositionY(self.m_listQuest:getPositionY() - addHeight)
    self.m_listQuest:setContentSize(CCSize(self.m_listQuest:getContentSize().width, self.m_listQuest:getContentSize().height + addHeight))

    local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    layer:setPositionY(layer:getPositionY() - addHeight)
    self:addChild(layer,-999)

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
        MyPrint("KingdomThroneQuestView:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
        touchif:comFunc("setTouchEnabled", dic1)
    end

    local scrollView = cc.ScrollView:create()
    if scrollView ~= nil then
        scrollView:setViewSize(self.m_listQuest:getContentSize())
        scrollView:setPosition(cc.p(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_listQuest:addChild(scrollView);
    end
    self.scrollView = scrollView
    self.scrollView:setTouchEnabled(true)

    self.m_titleTxt:setString(getLang("170201"))
    self.m_desLabel:setString(getLang("170204"))

    --xml
    KingdomThroneQuestManager.initQuestInfoFromXML()
    self.m_questInfo = KingdomThroneQuestManager.QuestInfo
    -- dump(self.m_questInfo,"KingdomThroneQuestView: self.m_questInfo ")

    --info
    KingdomThroneQuestManager.getQuestInfo()

    return true
end

function KingdomThroneQuestView:getAllScore( )
    
    for k,v in pairs(self.m_questInfo) do
        if type(v) ~= "number" then
            if v.reward then 
            local rewardRead = string.split(v.reward,"|")--100;1000|200;2000|500;10000
            for i,j in ipairs(rewardRead) do
                local smallReward = string.split(j,";")
                if v.currentCount then
                    if tonumber(v.currentCount) >= tonumber(smallReward[1]) then
                        self.m_allScore = self.m_allScore + smallReward[2]
                    end
                end
            end
            elseif v.rate and v.num then --特殊奖励
                if CCCommonUtilsForLua:isFunOpenByKey("wk_palace")  then --夺取开关
                    self.m_desTipsLabel:setVisible(true)
                    self.m_desTipsLabel:setString(getLang("170202",v.rate,v.num))
                else
                    self.m_desTipsLabel:setVisible(false) 
                    self.m_desLabel:setPositionY(self.m_desLabel:getPositionY() - 26 )
                end
            end

        end
        
    end
    self.m_allScore = self.m_allScore + KingdomThroneQuestManager.QuestOtherScore
end

function KingdomThroneQuestView:refreshView()
    if self.m_questInfo == nil then
        return 
    end

    self.m_allScore = 0
    self:getAllScore()
    self.m_rewardLabel:setString(getLang("170203"))
    self.m_rewardNum:setString(tostring(self.m_allScore))

    if self.scrollView ~= nil then
        self.scrollView:getContainer():removeAllChildren()
        local cH = self.m_listQuest:getContentSize().height
        local height = 0
        local mainNode = cc.Node:create();
        for k,v in pairs(self.m_questInfo) do
            if type(v) ~= "number" and v.reward ~= nil then
                local cell = KingdomThroneQuestCell:create(k)
                mainNode:addChild(cell)
                height = height + Quest_Cell_Height
                cell:setPosition(cc.p(0, 0 - height))
            end
        end

        self.scrollView:addChild(mainNode);
        mainNode:setPosition(cc.p(0, height))
        self.scrollView:setContentSize(CCSize(self.m_listQuest:getContentSize().width,height))
        self.scrollView:setContentOffset(CCPoint(0, cH - height))
    end
end

function KingdomThroneQuestView:onEnter()
    MyPrint("KingdomThroneQuestView:onEnter")
    local function onRefresh( ref )
        self:refreshView()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "kingdom_quest_refresh")
    MyPrint("KingdomThroneQuestView:onEnter registerScriptObserver")
end

function KingdomThroneQuestView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "kingdom_quest_refresh")
end

function KingdomThroneQuestView:onTouchBegan(x, y)
  
end

function KingdomThroneQuestView:onTouchMoved(x, y)
end

function KingdomThroneQuestView:onTouchEnded(x, y)
  
end

function KingdomThroneQuestView:onTipBtnClick()
    LuaController:call("showFAQ","")
end

return KingdomThroneQuestView







