--@author: mm
--@date: 2017-01-24

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local cc = cc
-- local isTouchInside = isTouchInside
-- local CC_CMDITOA = CC_CMDITOA 
-- local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local PopupViewController = PopupViewController
-- local CCLoadSprite = CCLoadSprite
-- local CCLoadSpriteType = CCLoadSpriteType
-- local GlobalData = GlobalData
-- local GameController = GameController
-- local ArmedRankController = ArmedRankController
-- local GCMRewardController = GCMRewardController
-- local FaqHelper = FaqHelper
-- local pairs = pairs
-- local ipairs = ipairs
-- local table = table
-- local tonumber = tonumber
-- local tostring = tostring
-- local isTouchTriggered = isTouchTriggered
-- local RewardTypeConfig = RewardTypeConfig

--const
local MILITARY_RANK_INFO = "military.rank.info"  --//军衔主界面
local MILITARY_RANK_AWARD_RECEIVE = "military.rank.award.receive"  --//领取军衔每周奖励

--class
local ArmedStateView = class("ArmedStateView",
    function()
        return PopupBaseView:create()
    end
)

--fields
ArmedStateView.m_listNode = nil -- CCSafeObject<CCNode> 
ArmedStateView.m_playerHeadNode = nil -- CCSafeObject<CCNode> 
ArmedStateView.m_armedIcon = nil -- CCSafeObject<CCSprite> 
ArmedStateView.m_armedName = nil -- CCSafeObject<CCLabelIF> 
ArmedStateView.m_armedLevel = nil -- CCSafeObject<CCLabelIF> 
ArmedStateView.m_armedPoint = nil -- CCSafeObject<CCLabelIF> 
ArmedStateView.m_armedHonor = nil -- CCSafeObject<CCLabelIF> 
ArmedStateView.m_armedPointLW = nil -- CCSafeObject<CCLabelIF> 
ArmedStateView.m_armedRankLW = nil -- CCSafeObject<CCLabelIF> 
ArmedStateView.m_weeklyAward = nil -- CCSafeObject<CCLabelIF> 
ArmedStateView.m_weeklyAwardBack = nil -- CCSafeObject<CCScale9Sprite> 

ArmedStateView.m_expLeft = nil -- CCSafeObject<CCSprite> 
ArmedStateView.m_expRight = nil -- CCSafeObject<CCSprite> 

ArmedStateView.m_backSprite = nil -- CCSafeObject<CCScale9Sprite> 

ArmedStateView.m_btnGetPrize = nil -- CCSafeObject<CCControlButton> 
ArmedStateView.m_btnPrizeShow = nil -- CCSafeObject<CCControlButton> 

ArmedStateView.m_btnSkill = nil -- CCSafeObject<CCControlButton> 
ArmedStateView.m_bottomNode = nil -- CCSafeObject<CCNode> 

ArmedStateView.startPoint = nil -- Vec2 
ArmedStateView.descPanel = nil -- CCSafeObject<ItemDescPanel> 
ArmedStateView.prizeList = nil -- std::vector<CCSafeObject<Node>>
ArmedStateView.m_civilizationLevel = nil
--functions
function ArmedStateView:create()
    local ret = ArmedStateView.new()
    if (ret and ret:initView()) then
        --
    else
        ret = nil
    end
    return ret
end

function ArmedStateView:onEnter()
    self:setTitleName(_lang("171014"))
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)
    -- PopupBaseView:onEnter()
    self:scheduleUpdate()
end

function ArmedStateView:onExit()
    self:setTouchEnabled(false)
    -- PopupBaseView:onExit()
    self:unscheduleUpdate()
end

function ArmedStateView:onEnterFrame(dt)
    if self.resetTimeStamp == nil then return end
     if tonumber(self.resetTimeStamp) == nil then return end

    local now = LuaController:call("getWorldTime")
    local remain = math.ceil(self.resetTimeStamp - now)
    if remain > 0 then
        self.m_resetTimeLabel:setString(getLang("165288", format_time(remain)))
    else
        self.m_weeklyAward:setString("")
        self.m_resetTimeLabel:setString("")
        self.m_resetTimeLabel:setVisible(false)
        -- self:requestData()
    end
end

function ArmedStateView:scheduleUpdate()
    local function updatefunc(dt) self:onEnterFrame(dt) end 
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function ArmedStateView:unscheduleUpdate()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function ArmedStateView:initView()
    if self:init(true) == false then
        Dprint("ArmedStateView init error")
        return false
    end


    self:setIsHDPanel(true)
    CCLoadSprite:doResourceByCommonIndex(7, true)
    CCLoadSprite:doResourceByCommonIndex(11, true)
    CCLoadSprite:doResourceByCommonIndex(306, true)
    CCLoadSprite:doResourceByCommonIndex(505, true)
    CCLoadSprite:doResourceByCommonIndex(513, true)
    CCLoadSprite:doResourceByCommonIndex(310, true)
    CCLoadSprite:doResourceByCommonIndex(518, true)

    --读取ccbi
    if CCBLoadFile("ArmedStateView_Lua.ccbi", self) == nil then
        return false
    end
    
    local designScale = 1
    if (CCCommonUtils:isIosAndroidPad()) then
        designScale=2.4
    end
    
    local extHeight=self:getExtendHeight()
    local addY = self.m_btnSkill:getPositionY()
    
    if (extHeight>1) then
        self.m_btnSkill:setPositionY(-extHeight+self.m_btnSkill:getContentSize().height/2+15)
        addY = addY-self.m_btnSkill:getPositionY()
        self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY()-addY)
        self.m_backSprite:setScaleY((self.m_backSprite:getContentSize().height+addY)/self.m_backSprite:getContentSize().height)
        
        local awardBackHeight = self.m_weeklyAwardBack:getContentSize().height
        if (addY > awardBackHeight) then
            self.m_weeklyAwardBack:setVisible(true)
            self.m_weeklyAward:setVisible(true)
            addY = addY - awardBackHeight
        end
        local addHeight = addY
        if (addHeight>70*designScale) then
            addHeight=70*designScale
        end
        self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height+addHeight))
        self.m_listNode:setPositionY(self.m_listNode:getPositionY()-addY*3/5-awardBackHeight)
        self.m_btnGetPrize:setPositionY(self.m_btnGetPrize:getPositionY()-addY*4/5-awardBackHeight)
        self.m_btnPrizeShow:setPositionY(self.m_btnGetPrize:getPositionY())
    end

    CCCommonUtils:setButtonTitle(self.m_btnGetPrize, _lang("171021"))
    CCCommonUtils:setButtonTitle(self.m_btnPrizeShow, _lang("171024"))
    CCCommonUtils:setButtonTitle(self.m_btnSkill, _lang("171023"))
    self.m_btnGetPrize:setEnabled(false)
    self.m_btnGetPrize:setVisible(false)


    local m_info = GlobalData:call("shared"):getProperty("playerInfo")
    local picSize = 160
    
    local pic = CCLoadSprite:createSprite(m_info:call("getPic"), CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    if (pic) then
        self.m_playerHeadNode:addChild(pic)
        pic:setScale(picSize/pic:getContentSize().width)
        pic:setPosition(cc.p(picSize/2, picSize/2))
    end
    local m_headImgNode = HFHeadImgNode:call("create")
    if (m_info:call("isUseCustomPic")) then
        m_headImgNode:call("initHeadImgUrl2", self.m_playerHeadNode, m_info:call("getCustomPicUrl"), 1.0, picSize, true, cc.p(picSize/2, picSize/2))
    end
    self.descPanel=nil

    self.pertcentLabel = cc.LabelTTF:create()
    self.pertcentLabel:setColor(cc.c3b(223, 212, 193))
    self.pertcentLabel:setFontSize(24)
    local x, y = self.m_expRight:getPosition()
    local par = self.m_expRight:getParent()
    self.pertcentLabel:setPosition(x, y)
    par:addChild(self.pertcentLabel)

    self:requestData()
    self.m_civilizationLevel:setColor(CivilizationController:getCivilizationColorByType(CivilizationController:getCivilizationType()))
    -- self.m_civilizationLevel:setString(CivilizationController:getCivilizationNameByType(CivilizationController:getCivilizationType())..getLang("132234"))
    local curCivil = CivilizationController:getCivilizationType()
    if curCivil == 1 then 
        self.m_civilizationLevel:setString(getLang("165474"))
    elseif curCivil == 2 then 
        self.m_civilizationLevel:setString(getLang("165475"))
    elseif curCivil == 3 then
        self.m_civilizationLevel:setString(getLang("165476"))
    elseif curCivil == 4 then
        self.m_civilizationLevel:setString(getLang("165497"))    
    end
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    
    return true
end

function ArmedStateView:requestData()
    self.lastRanking = nil
    self.resetTimeStamp = nil
    GameController:call("getInstance"):call("showWaitInterface")
    local ArmedCommand = Drequire("game.command.ArmedCommand")
    local function laFunc(dictTable, dict)
        dump(dictTable, "dictTable")
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedCommand:create(MILITARY_RANK_INFO, laFunc)
    cmd:sendAndRelease()
end

function ArmedStateView:getDataCallBack(dictTable, dict) --void|CCObject*
    --在机制上，success的返回才会走到这，原C中也并未对fail进行处理。
    GameController:call("getInstance"):call("removeWaitInterface")
    local info = dict
    ArmedRankController:call("getInstance"):call("updateArmedRankData", info)
    self.lastRanking = dictTable["lastRanking"]
    self.armedExp = dictTable["rankingExp"]
    self.armedExpMax = dictTable["nextRankExp"]
    self.resetTimeStamp = GlobalData:call("changeTime", dictTable["clearTime"] / 1000)
    --self.resetTimeStamp = LuaController:call("getWorldTime") + 10
    local awardArr = dictTable["awardArr"]
    self:onEnterFrame()
    self:updateView(awardArr)
end

function ArmedStateView:updateView(awardArr) --void|CCArray*/arrayTable
    --反正意思就是要清空是吧。
    -- if (self.prizeList.size()>0) then
    --     self.prizeList.clear()
    -- end
    self.prizeList = {}

    local armedInfo = ArmedRankController:call("getInstance"):call("getArmedRankInfo") --ArmedRankInfo
    
    local level = armedInfo:call("getLevel")

    self.m_armedLevel:setString(_lang_1("171015", tostring(level)))
    self.m_armedPoint:setString(_lang_1("171017", tostring(armedInfo:call("getArmedPoint"))))
    self.m_armedHonor:setString(_lang_1("171018", tostring(armedInfo:call("getArmedHonor"))))
    self.m_armedPointLW:setString(_lang_1("171020", tostring(armedInfo:call("getArmedPointLastWeek"))))

    local armedRankLW = armedInfo:call("getArmedRankLastWeek")
    if (armedRankLW <= 0) then
        self.m_armedRankLW:setString(_lang_1("171019", _lang("171172")))
    else
        self.m_armedRankLW:setString(_lang_1("171019", tostring(armedRankLW)))
    end
    
    if self.lastRanking and tonumber(self.lastRanking) and tonumber(self.lastRanking) > 0 then
        self.m_weeklyAward:setString(getLang("165289", self.lastRanking))
    else
        self.m_weeklyAward:setString(_lang("171022"))
    end
    
    if (level>0) then
        -- self.m_armedName:setString(ArmedRankController:call("getArmedLevelName", level))
        self.m_armedName:setString(ArmedRankControllerInLua:getArmedLevelName(level))
        self.m_armedIcon:setSpriteFrame(CCLoadSprite:call("getSF", ArmedRankController:call("getArmedLevelIcon", level)))
    else
        self.m_armedName:setVisible(false)
        self.m_armedIcon:setVisible(false)
    end
    if (awardArr==nil) then
        return
    end
    self.m_listNode:removeAllChildren()
    local m_scrollView = cc.ScrollView:create(self.m_listNode:getContentSize())
    m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    m_scrollView:setAnchorPoint(cc.p(0, 0))
    self.m_listNode:addChild(m_scrollView)
    local scrollLayer = cc.Layer:create()
    local width = self.m_listNode:getContentSize().height

    local count = table.nums(awardArr)
    for i = 0, count - 1, 1 do
        local reward = awardArr[i + 1] --dict*
        local cell = self:getPrizeNode(reward)
        scrollLayer:addChild(cell)
        cell:setScale((width-5)/114)
        cell:setPosition(cc.p(i*width+8,5))
        table.insert(self.prizeList, cell)
    end
    m_scrollView:setTouchEnabled(count > 4)
    -- m_scrollView:setTouchPriority(-2000)
    m_scrollView:setContainer(scrollLayer)
    scrollLayer:setContentSize(cc.size(count*width, self.m_listNode:getContentSize().height))
    scrollLayer:setPosition(cc.p(0, 0))
    m_scrollView:updateInset()
    self.m_btnGetPrize:setEnabled(armedInfo ~= nil and not armedInfo:call("getPrizeReceived"))
    
    local expScale = armedInfo:call("getArmedExpPercent")
    if (expScale <= 0.5) then
        self.m_expRight:setScaleX(0)
        self.m_expLeft:setScaleX(expScale*2)
    else
        self.m_expLeft:setScaleX(1)
        self.m_expRight:setScaleX((expScale-0.5)*2)
    end
    
    self.armedExp = tonumber(self.armedExp) or 0
    self.armedExpMax = tonumber(self.armedExpMax) or 1
    --超过最大值显示max
    if self.armedExp >= self.armedExpMax then
        self.pertcentLabel:setString(getLang("169814"))
    else
        self.pertcentLabel:setString(self.armedExp .. "/" .. self.armedExpMax) 
    end

    self.m_civilizationLevel:setString(CivilizationController:getCivilizationNameByType(CivilizationController:getCivilizationType())..getLang("132234"))
end

function ArmedStateView:onTouchBegan(x, y)
    if (self.descPanel) then
        self.descPanel:removeFromParentAndCleanup()
        self.descPanel=nil
    end
    self.startPoint = cc.p(x, y)
    return true
end

function ArmedStateView:onTouchEnded(x, y)
    if not isTouchTriggered(x, y, self.startPoint) then
        return
    end
    local size = table.nums(self.prizeList)
    for i = 0, size - 1, 1 do
        local node = self.prizeList[i + 1]
        if (node:getParent()~=nil) then
            local nodePoint = node:getParent():convertToNodeSpace(cc.p(x, y))
            if cc.rectContainsPoint(node:getBoundingBox(), nodePoint) then
                self:addItemDesc(tostring(node:getTag()), node:getParent():convertToWorldSpace(cc.p(node:getPosition())), node:getContentSize().width*node:getScale())
                break
            end
        end
    end
end

function ArmedStateView:addItemDesc(itemId, worldPoint, nodeSize) --void|str,vec2,float
    if (self.descPanel) then
        self.descPanel:removeFromParent()
    end
    
    local designScale = 1
    if (CCCommonUtils:isIosAndroidPad()) then
        designScale = 2.6
    end

    local ItemDescPanel = Drequire("game.MilitaryRank.ItemDescPanel")
    self.descPanel = ItemDescPanel:create(itemId)
    self:addChild(self.descPanel)
    self.descPanel:setScale(designScale)
    local itemSize = nodeSize
    local panelPoint = cc.p(cc.Director:getInstance():getIFWinSize().width/2 - self.descPanel:getContentSize().width*designScale/2, worldPoint.y+(itemSize+15)*designScale)
    self.descPanel:setPosition(self:convertToNodeSpace(panelPoint))
    self.descPanel:addArrow(cc.p(itemSize*designScale/2+worldPoint.x,worldPoint.y+(itemSize+5)*designScale))
end

function ArmedStateView:onArmedSkillClick(pSender, event)
    local resetTimeStamp = self.resetTimeStamp
    local ArmedSkillView = Drequire("game.MilitaryRank.ArmedSkillView")
    PopupViewController:addPopupInView(ArmedSkillView:create(resetTimeStamp))
end

function ArmedStateView:onGetPrizeClick(pSender, event)
    GameController:call("getInstance"):call("showWaitInterface")
    local ArmedCommand = Drequire("game.command.ArmedCommand")
    local function laFunc(dictTable, dict)
        self:prizeReceiveCallBack(dictTable, dict)
    end
    local cmd = ArmedCommand:create(MILITARY_RANK_AWARD_RECEIVE, laFunc)
    cmd:sendAndRelease()
end

function ArmedStateView:onPrizeShowClick(pSender, event)
    local ArmedPrizeView = Drequire("game.MilitaryRank.ArmedPrizeView")
    PopupViewController:addPopupView(ArmedPrizeView:create(false))
end

function ArmedStateView:onHelpBtnClick(pSender, event)
    FaqHelper:call("getInstance"):call("showSingleFAQ", "45234")
end

function ArmedStateView:prizeReceiveCallBack(dictTable, dict)
    --在机制上，success的返回才会走到这，原C中也并未对fail进行处理。
    GameController:call("getInstance"):call("removeWaitInterface")
    self.m_btnGetPrize:setEnabled(false)

    local info = dict
    ArmedRankController:call("getInstance"):call("updateArmedRankData",info)
    if (dictTable["awardArr"] ~= nil) then
        local arr = info:objectForKey("awardArr")
        GCMRewardController:call("getInstance"):call("retReward2", arr, true)
    end
end

--MM: 从DragonBattleJoinView中抽取的，或许在以后的其他地方有用吧。
function ArmedStateView:getPrizeNode(item) --cc.Node*|dictTable
    local node = cc.Node:create()
    
    local back = CCLoadSprite:createSprite("icon_kuang.png")
    node:setContentSize(back:getContentSize())
    node:addChild(back)
    local itemSize = node:getContentSize().width
    back:setPosition(cc.p(itemSize/2, itemSize/2))
    
    local m_type = tonumber(item["type"])
    local color = 1
    local tmpCellName = ""
    local picName = ""
    local number= tonumber(item["value"])
    if (m_type == RewardTypeConfig.R_WOOD or m_type == RewardTypeConfig.R_STONE or m_type == RewardTypeConfig.R_IRON or m_type == RewardTypeConfig.R_FOOD or m_type == RewardTypeConfig.R_SILVER or m_type == RewardTypeConfig.R_YINBI or m_type == RewardTypeConfig.R_SANDSTONE or m_type == RewardTypeConfig.R_CARBITE or m_type == RewardTypeConfig.R_MARBLE or m_type == RewardTypeConfig.R_GRANITE or m_type == RewardTypeConfig.R_LIMESTONE) then--//资源
        picName = CCCommonUtils:call("getResourceIconByType", m_type)
        tmpCellName = CCCommonUtils:call("getResourceNameByType", m_type)
    elseif (m_type == RewardTypeConfig.R_GOODS) then --//道具
        local value = item["value"] --dictT
        local m_itemId = ""
        if (value["id"]) then
            m_itemId = value["id"]
        elseif (value["itemId"]) then
            m_itemId = value["itemId"]
        end
        local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", atoi(m_itemId))
        tmpCellName = toolInfo:call("getName")
        picName = toolInfo:getProperty("icon") .. ".png"
        color = toolInfo:getProperty("color")
        --//CCCommonUtils:call("createGoodsIcon", toolInfo.itemId, node, CCSize(120, 120))
        if (value["num"]) then
            number = tonumber(value["num"])
        elseif (value["rewardAdd"]) then
            number = tonumber(value["rewardAdd"])
        end
        node:setTag(atoi(m_itemId))
    elseif (m_type == RewardTypeConfig.R_POWER) then
        picName = "icon_combat.png"
        tmpCellName = "Power"
    elseif (m_type == RewardTypeConfig.R_EXP) then
        picName = "icon_exp.png"
        tmpCellName = "Exp"
    elseif (m_type == RewardTypeConfig.R_GOLD) then
        picName = "ui_gold.png"
        tmpCellName = "Glod"
    elseif(m_type == RewardTypeConfig.R_CRYSTAL) then
        picName = "shuijing.png"
        tmpCellName = "Crystal"
    else
        picName = RewardController:call("getInstance"):call("getPicByType", m_type, number)
    end
    local pic = CCLoadSprite:createSprite(picName)
    if (pic) then
        if (color>=0) then
            local iconBg = CCLoadSprite:createSprite(CCCommonUtils:call("getToolBgByColor", color))
            CCCommonUtils:setSpriteMaxSize(iconBg,itemSize-25,true)
            node:addChild(iconBg)
            iconBg:setPosition(cc.p(itemSize/2, itemSize/2))
        end
        CCCommonUtils:setSpriteMaxSize(pic, itemSize-25, true)
        node:addChild(pic)
        pic:setPosition(cc.p(itemSize/2, itemSize/2))
    end
    local labelBack = CCLoadSprite:createSprite("frame_03.png")
    node:addChild(labelBack)
    labelBack:setPosition(cc.p(itemSize/2, labelBack:getContentSize().height/2))
    labelBack:setScaleX((itemSize-15)/labelBack:getContentSize().width)
    local strNumber = tostring(number)
    local label = cc.Label:createWithSystemFont(strNumber, "Helvetica", 20)
    node:addChild(label)
    label:setAnchorPoint(cc.p(1, 0.5))
    label:setPosition(cc.p(itemSize-10,labelBack:getPositionY()+5))
    label:setColor(cc.c3b(220, 195, 161))
    return node
end

return ArmedStateView
