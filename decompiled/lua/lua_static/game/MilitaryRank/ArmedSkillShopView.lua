--@author:mm
--@date:2017.02.06

--pre decl
local Drequire = Drequire
local Dprint = Dprint

local cc = cc
local CCCommonUtils = CCCommonUtilsForLua
local CCLoadSprite = CCLoadSprite
local _lang = _lang
local _lang_1 = _lang_1
local _lang_2 = _lang_2
local tostring = tostring
local tonumber = tonumber
local GameController = GameController
local ArmedRankController = ArmedRankController

--const
local TOP_HEIGHT = 75
local TOP_HEIGHT_HD = 154
local MILITARY_RANK_SHOP_SKILL = "military.rank.shop.skill" --//打开技能商店界面
local MILITARY_RANKING_LEVEL_UP = "military.rank.skill.levelup"  --//升级技能接口，需要技能ID作为参数

--class
local ArmedSkillShopView = class("ArmedSkillShopView",
    function()
        return cc.Node:create()
    end
)

--fields
ArmedSkillShopView.m_listNode = nil --CCSafeObject<Node> 
ArmedSkillShopView.m_armedPoint = nil --CCSafeObject<CCLabelIF> 
ArmedSkillShopView.scrollLayer = nil --CCSafeObject<cc.Node>
ArmedSkillShopView.m_scrollView = nil --CCSafeObject<CCScrollView> 

--functions
function ArmedSkillShopView:create()
    local ret = ArmedSkillShopView.new()
    if (ret and ret:initView()) then
        --
    else
        ret = nil
    end
    return ret
end

function ArmedSkillShopView:initView()
    MyPrint("ArmedSkillShopView:initView")
    -- if self:init(true) == false then
    --     Dprint("ArmedSkillShopView init error")
    --     return false
    -- end

    -- self:setIsHDPanel(true)
    CCLoadSprite:doResourceByCommonIndex(513, true)
    CCLoadSprite:doResourceByCommonIndex(4, true)
    CCLoadSprite:doResourceByCommonIndex(518, true)

    local ccb = CCBLoadFile("ArmedItemShop_Lua.ccbi", self)
    MyPrint("ccb, ", ccb)
    if ccb == nil then
        return false
    end

    -- local dh = TOP_HEIGHT + 5
    -- if (CCCommonUtils:isIosAndroidPad()) then
    --     dh = TOP_HEIGHT_HD + 5
    -- end
    -- ccb:setPositionY(ccb:getPositionY()-dh)
    
    -- local extHeight = self:getExtendHeight()-dh

    local winsize = getWinSize()
    local extHeight = winsize.height - 852
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        extHeight = winsize.height - 2048
        extHeight = extHeight / 2.4
    end

    self.m_isFirstIn = true

    self.m_listNode:setContentSize(cc.size(self.m_listNode:getContentSize().width, self.m_listNode:getContentSize().height+extHeight))
    self.m_listNode:setPositionY(self.m_listNode:getPositionY())
    
    self.m_scrollView = cc.ScrollView:create(self.m_listNode:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_listNode:addChild(self.m_scrollView,100)
    self.scrollLayer = cc.Node:create()
    self.m_scrollView:setContainer(self.scrollLayer)
    
    
    -- GameController:call("getInstance"):call("showWaitInterface")
    local ArmedCommand = Drequire("game.command.ArmedCommand")
    local function laFunc(dictTable, dict)
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedCommand:create(MILITARY_RANK_SHOP_SKILL, laFunc)
    cmd:sendAndRelease()

    registerNodeEventHandler(self)
    return true
end

function ArmedSkillShopView:onEnter()
    -- self:setTitleName(_lang("171049"))
    -- PopupBaseView:onEnter()
end

function ArmedSkillShopView:onExit()
    -- PopupBaseView:onExit()
end


function ArmedSkillShopView:getDataCallBack(dictTable, dict)
    -- GameController:call("getInstance"):call("removeWaitInterface")

    local dataDic = dict
    -- //auto dataDic = (CCDictionary *)info:objectForKey("p")
    local arc = ArmedRankController:call("getInstance")
    arc:call("updateArmedRankData", dataDic)
    CCSafeNotificationCenter:call("postNotification", "msg_refresh_armed_pts")
    -- self.m_armedPoint:setString( tostring(arc:call("getArmedRankInfo"):call("getArmedHonor")) )

    if (dictTable["skillGot"] ~= nil) then
        local skillGot = dictTable["skillGot"]
        ArmedRankControllerInLua:setGotSkill(skillGot)
    end

    if (dictTable["skillArr"] ~= nil) then
        local dataArr = dictTable["skillArr"] --arrayT
        self:updateScorllView(dataArr)
    end

    if (dictTable["skillBuffArr"] ~= nil) then
        local dataArr = dataDic:objectForKey("skillBuffArr") --CCArray
        arc:call("updateArmedBuffArr", dataArr)
    end
end

function ArmedSkillShopView:armedSkillLearn(skillId) --void|string
    -- GameController:call("getInstance"):call("showWaitInterface")
    local ArmedCommand = Drequire("game.command.ArmedCommand")
    local function laFunc(dictTable, dict)
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedCommand:create(MILITARY_RANKING_LEVEL_UP, laFunc)
    cmd:putParam("skillId", CCString:create(skillId))
    cmd:sendAndRelease()
end

function ArmedSkillShopView:updateScorllView(dataArr) --void|arrayT
    self.scrollLayer:removeAllChildren()
    if (dataArr==nil) then
        return
    end

    local rewardHeight = 0
    local designScale = 1
    if (CCCommonUtils:isIosAndroidPad()) then
        -- designScale = 2.4
    end
    local ArmedSkillCell = Drequire("game.MilitaryRank.ArmedSkillCell")
    local count = #dataArr
    for i = 0, count - 1, 1 do
        local skill = tostring(dataArr[i + 1])
        local cell = ArmedSkillCell:create(skill, self)
        cell:setScale(designScale)
        self.scrollLayer:addChild(cell)
        local posX = 5 * designScale
        local posY = rewardHeight
        rewardHeight = rewardHeight + cell:getContentSize().height * designScale + 10
        cell:setPosition(cc.p(posX, posY))
    end
    local offset = self.m_scrollView:getContentOffset()
    offset.y = math.max(self.m_scrollView:minContainerOffset().y, math.min(self.m_scrollView:maxContainerOffset().y, offset.y))
    self.scrollLayer:setContentSize(cc.size(self.m_scrollView:getViewSize().width, rewardHeight-10))
    self.scrollLayer:setPosition(cc.p(0, self.m_scrollView:getViewSize().height-self.scrollLayer:getContentSize().height))
    self.m_scrollView:updateInset()
    if self.m_isFirstIn then
        self.m_isFirstIn = false
        self.m_scrollView:setContentOffset(cc.p(0, self.m_scrollView:getViewSize().height-self.scrollLayer:getContentSize().height))
    else
        self.m_scrollView:setContentOffset(offset)
    end
end

return ArmedSkillShopView






