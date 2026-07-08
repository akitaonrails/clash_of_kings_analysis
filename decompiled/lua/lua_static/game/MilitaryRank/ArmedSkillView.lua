--@author: mm
--@date: 2017-01-26

--pre decl
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local math = math
-- local cc = cc
-- local isTouchInside = isTouchInside
-- local CCBLoadFile = CCBLoadFile
-- local CC_CMDITOA = CC_CMDITOA 
-- local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local PopupViewController = PopupViewController
-- local CCLoadSprite = CCLoadSprite
-- local GlobalData = GlobalData
-- local GameController = GameController
-- local ArmedRankController = ArmedRankController
-- local tostring = tostring
-- local string = string

--const
local MILITARY_RANK_EFFECT = "military.rank.effect"  --军衔技能与效果界面

--class
local ArmedSkillView = class("ArmedSkillView",
    function()
        return PopupBaseView:create()
    end
)

--fields
ArmedSkillView.scrollLayer = nil --CCSafeObject<cc.Node> 
ArmedSkillView.m_scrollView = nil --CCSafeObject<cc.ScrollView> 
ArmedSkillView.m_playerHeadNode = nil --CCSafeObject<cc.Node> 
ArmedSkillView.m_bottomNode = nil --CCSafeObject<cc.Node> 
ArmedSkillView.m_armedRankIcon = nil --CCSafeObject<CCSprite> 
ArmedSkillView.m_btnMoreSkill = nil --CCSafeObject<CCControlButton> 
ArmedSkillView.m_backSprite = nil --CCSafeObject<CCScale9Sprite> 
ArmedSkillView.m_armedName = nil --CCSafeObject<CCLabelIF> 
ArmedSkillView.m_armedLevel = nil --CCSafeObject<CCLabelIF> 

ArmedSkillView.m_armedSkill = nil --CCSafeObject<CCLabelIF> 

ArmedSkillView.m_armedEffect1 = nil --CCSafeObject<CCLabelIF> 
ArmedSkillView.m_armedEffect2 = nil --CCSafeObject<CCLabelIF> 

ArmedSkillView.m_skillScrollNode = nil --CCSafeObject<cc.Node> 

ArmedSkillView.m_armedEffectNone = nil --CCSafeObject<CCLabelIF> 
ArmedSkillView.m_armedSkillNone = nil --CCSafeObject<CCLabelIF> 
ArmedSkillView.m_skillButton1 = nil
ArmedSkillView.m_skillButton2 = nil
ArmedSkillView.m_skillButton3 = nil

--functions
function ArmedSkillView:create(resetTimeStamp)
    local ret = ArmedSkillView.new()
    if (ret and ret:initView(resetTimeStamp)) then
        --
    else
        ret = nil
    end
    return ret
end

function ArmedSkillView:initView(resetTimeStamp) 
    if self:init(true) == false then
        Dprint("ArmedSkillView init error")
        return false
    end

    self:setIsHDPanel(true)
    CCLoadSprite:doResourceByCommonIndex(7, true)
    CCLoadSprite:doResourceByCommonIndex(505, true)
    CCLoadSprite:doResourceByCommonIndex(513, true)
    CCLoadSprite:doResourceByCommonIndex(518, true)

    --读取ccbi
    if CCBLoadFile("ArmedSkillView_Lua.ccbi", self) == nil then
        return false
    end
    
    local designScale = 1
    
    if (CCCommonUtils:isIosAndroidPad()) then
        designScale = 2.4
    end
    
    CCCommonUtils:setButtonTitle(self.m_btnMoreSkill, _lang("171027"))
    CCCommonUtils:setButtonTitle(self.m_skillButton1,getLang("165480"))
    CCCommonUtils:setButtonTitle(self.m_skillButton2,getLang("165482"))
    CCCommonUtils:setButtonTitle(self.m_skillButton3,getLang("165481"))
    if CCCommonUtilsForLua:isFunOpenByKey("wr_rank_on") then 
        CCCommonUtils:setButtonTitle(self.m_skillButton4,getLang("165498")) -- 华夏文明
    else
        CCCommonUtils:setButtonTitle(self.m_skillButton4,getLang("103073")) -- 敬请期待
    end
    MyPrint("ArmedSkillView:initView",CivilizationController:getCivilizationType())
    if CivilizationController:getCivilizationType() == 1 then
        self.m_skillButton1:setEnabled(false)
    elseif CivilizationController:getCivilizationType() == 2 then
        self.m_skillButton2:setEnabled(false)
    elseif CivilizationController:getCivilizationType() == 3 then
        self.m_skillButton3:setEnabled(false)
    elseif CivilizationController:getCivilizationType() == 4 then 
        self.m_skillButton4:setEnabled(false)
    end
    local extHeight = self:getExtendHeight()
    
    if (extHeight>1) then
        local addY = self.m_btnMoreSkill:getPositionY()
        self.m_btnMoreSkill:setPositionY(-extHeight+self.m_btnMoreSkill:getContentSize().height/2+20)
        addY = addY-self.m_btnMoreSkill:getPositionY()
        self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY()-addY)
        self.m_armedSkillNone:setPositionY(self.m_armedSkillNone:getPositionY()-addY/2)
        
        local scale = (addY+self.m_backSprite:getContentSize().height+5) / self.m_backSprite:getContentSize().height
        self.m_backSprite:setScaleY(scale)
        self.m_skillScrollNode:setPositionY(self.m_skillScrollNode:getPositionY()-addY)
        self.m_skillScrollNode:setContentSize(cc.size(self.m_skillScrollNode:getContentSize().width, self.m_skillScrollNode:getContentSize().height+addY))
    end
    
    self.m_scrollView = cc.ScrollView:create(self.m_skillScrollNode:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_skillScrollNode:addChild(self.m_scrollView,100)
    self.scrollLayer = cc.Node:create()
    self.m_scrollView:setContainer(self.scrollLayer)
    
    self.m_armedSkill:setString(_lang("171026"))
    
    self.m_armedEffectNone:setString(_lang("171073"))
    self.m_armedSkillNone:setString(_lang("171074"))
    self.m_armedEffectNone:setVisible(false)
    self.m_armedSkillNone:setVisible(false)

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

    registerNodeEventHandler(self)

    self.resetTimeStamp = resetTimeStamp
    self:onEnterFrame()
    self.m_civilizationLevel:setColor(CivilizationController:getCivilizationColorByType(CivilizationController:getCivilizationType()))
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
    return true
end

function ArmedSkillView:onEnterFrame(dt)
    if self.resetTimeStamp == nil then return end
    if tonumber(self.resetTimeStamp) == nil then return end

    local now = LuaController:call("getWorldTime")
    local remain = self.resetTimeStamp - now
    if remain > 0 then
        self.m_resetTimeLabel:setString(getLang("165288", format_time(remain)))
    else
        PopupViewController:call("goBackPopupView")
    end
end

function ArmedSkillView:scheduleUpdate()
    local function updatefunc(dt) self:onEnterFrame(dt) end 
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function ArmedSkillView:unscheduleUpdate()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function ArmedSkillView:onEnter()
    self:setTitleName(_lang("171025"))
    GameController:call("getInstance"):call("showWaitInterface")
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, CivilizationController:getCivilizationType(), laFunc)
    cmd:sendAndRelease()
    self:scheduleUpdate()
    -- PopupBaseView:onEnter()
end

function ArmedSkillView:onExit()
    self:unscheduleUpdate()
end

function ArmedSkillView:getDataCallBack(dictTable, dict)
    GameController:call("getInstance"):call("removeWaitInterface")

    -- auto info = dynamic_cast<CCDictionary*>(ret:getData())
    local arc = ArmedRankController:call("getInstance")
    local armedInfo = arc:call("getArmedRankInfo")
    local level = armedInfo:call("getLevel")
    -- self.m_armedName:setString(ArmedRankController:call("getArmedLevelName", level))
    self.m_armedName:setString(ArmedRankControllerInLua:getArmedLevelName(level))
    if (level > 0) then
        self.m_armedLevel:setString(_lang_1("171015", tostring(level)))
        self.m_armedRankIcon:setSpriteFrame(CCLoadSprite:call("getSF", ArmedRankController:call("getArmedLevelIcon", level)))
    else
        self.m_armedLevel:setVisible(false)
        self.m_armedRankIcon:setVisible(false)
    end
    
    local info = dictTable
    local haveSkill = false
    local skillArr = info["skillArr"]
    if (skillArr) then
        local dataArr = skillArr --arrayTable
        self:updateScorllView(dataArr)
        haveSkill = dataArr ~= nil and #dataArr > 0
    end

    self.m_armedSkillNone:setVisible(not haveSkill)
    local haveBuff = false
    if (info["statusArr"]) then
        local buffArr = info["statusArr"]
        local count = #buffArr
        for i = 0, count - 1, 1 do
            local dic = buffArr[i + 1] --dictTable
            local key = tostring(dic["statusId"])
            local effectInfo = arc:call("getEffectInfoByStatus", key)
            local descFinal = effectInfo:call("getDescFinal")
            MyPrint("key effectInfo descFinal",key,effectInfo,descFinal)
            if descFinal ~= "" then
                haveBuff = true
            end
            local label = self.m_armedEffect1
            if i > 0 then
                label = self.m_armedEffect2
            end
            if (effectInfo) then
                label:setString(descFinal)
            end
        end
    end
    
    self.m_armedEffectNone:setVisible(not haveBuff)
end

function ArmedSkillView:updateScorllView(dataArr) --arrayT
    self.scrollLayer:removeAllChildren()
    if (dataArr==nil) then
        return
    end
    local rewardHeight = 0
    local designScale = 1
    if (CCCommonUtils:isIosAndroidPad()) then
        designScale=1
    end
    local ArmedSkillEffectCell = Drequire("game.MilitaryRank.ArmedSkillEffectCell")
    local count = #dataArr
    for i = 0, count - 1, 1 do
        local skillId =  dataArr[i + 1] --__String*?
        local cell = ArmedSkillEffectCell:create(tostring(skillId))
        cell:setScale(designScale)
        self.scrollLayer:addChild(cell)
        local posX = 5 * designScale
        local posY = rewardHeight
        rewardHeight = rewardHeight + cell:getContentSize().height * designScale + 10
        cell:setPosition(cc.p(posX, posY))
    end
    self.scrollLayer:setContentSize(cc.size(self.m_scrollView:getViewSize().width, rewardHeight-10))
    self.scrollLayer:setPosition(cc.p(0, self.m_scrollView:getViewSize().height-self.scrollLayer:getContentSize().height))
    self.m_scrollView:updateInset()
end


function ArmedSkillView:onMoreSkillClick(pSender, event)
    -- local ArmedSkillShopView = Drequire("game.MilitaryRank.ArmedSkillShopView")
    -- PopupViewController:addPopupInView(ArmedSkillShopView:create())
    if CCCommonUtilsForLua:isFunOpenByKey("wr_skill_on") then
        local enterView = myRequire("game.MilitaryRank.ArmedItemsShopEnterView")
        PopupViewController:call("addPopupInView", enterView.create())
    else
        LuaController:flyHint("", "", getLang("137782"))
    end
end

function ArmedSkillView:onInfoClick(pSender, event)
    local ArmedPrizeView = Drequire("game.MilitaryRank.ArmedPrizeView")
    PopupViewController:addPopupView(ArmedPrizeView:create(true))
end


function ArmedSkillView:onSkillButton1Click(pSender, event)
    self.m_skillButton1:setEnabled(false)
    self.m_skillButton2:setEnabled(true)
    self.m_skillButton3:setEnabled(true)
    self.m_skillButton4:setEnabled(true)
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, 1, laFunc)
    cmd:sendAndRelease()
end

function ArmedSkillView:onSkillButton2Click(pSender, event)
    self.m_skillButton1:setEnabled(true)
    self.m_skillButton2:setEnabled(false)
    self.m_skillButton3:setEnabled(true)
    self.m_skillButton4:setEnabled(true)
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, 2, laFunc)
    cmd:sendAndRelease()
end

function ArmedSkillView:onSkillButton3Click(pSender, event)
    self.m_skillButton1:setEnabled(true)
    self.m_skillButton2:setEnabled(true)
    self.m_skillButton3:setEnabled(false)
    self.m_skillButton4:setEnabled(true)
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, 3, laFunc)
    cmd:sendAndRelease()
end

function ArmedSkillView:onSkillButton4Click(pSender, event)
    if not CCCommonUtilsForLua:isFunOpenByKey("wr_rank_on") then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("103073")) -- 敬请期待
        return
    end
    self.m_skillButton1:setEnabled(true)
    self.m_skillButton2:setEnabled(true)
    self.m_skillButton3:setEnabled(true)
    self.m_skillButton4:setEnabled(false)
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, 4, laFunc)
    cmd:sendAndRelease()
end
return ArmedSkillView





