--@author: mm
--@date: 2017-01-24

local CCCommonUtils = CCCommonUtilsForLua
local CustomUtility = Drequire("Editor.CustomUtility")

--const
local MILITARY_RANK_INFO = "military.rank.info"  --//军衔主界面
local MILITARY_RANK_EFFECT = "military.rank.effect"  --军衔技能与效果界面

--class
local ArmedStateNewView = class("ArmedStateNewView",
    function()
        return PopupBaseView:create()
    end
)

--functions
function ArmedStateNewView:create()
    local view = ArmedStateNewView.new()
    view.isPadScale = 1
    Drequire("game.MilitaryRank.ArmedStateNewView_ui"):create(view, 1)
    if view:initView() then
        return view
    end
end

function ArmedStateNewView:onEnter()
    self.ui.m_titleTxt:setString(getLang("171014"))
    GameController:call("getInstance"):call("showWaitInterface")
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getEffectDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, CivilizationController:getCivilizationType(), laFunc)
    cmd:sendAndRelease()

    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)
    -- PopupBaseView:onEnter()
    self:scheduleUpdate()
end

function ArmedStateNewView:onExit()
    self._showSkillDescNode = nil
    self._skillIdArr = nil
    self:setTouchEnabled(false)
    -- PopupBaseView:onExit()
    self:unscheduleUpdate()
end

function ArmedStateNewView:onEnterFrame(dt)
    if self.resetTimeStamp == nil then return end
    if tonumber(self.resetTimeStamp) == nil then return end

    local now = LuaController:call("getWorldTime")
    local remain = math.ceil(self.resetTimeStamp - now)
    if remain > 0 then
        self.ui.m_resetTimeLabel:setString(getLang("165288", format_time(remain)))
    else
        self.ui.m_resetTimeLabel:setString("")
        self.ui.m_resetTimeLabel:setVisible(false)
        -- self:requestData()
    end
end

function ArmedStateNewView:scheduleUpdate()
    local function updatefunc(dt) self:onEnterFrame(dt) end
    self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function ArmedStateNewView:unscheduleUpdate()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function ArmedStateNewView:initView()
    if self:init(true) == false then
        Dprint("ArmedStateNewView init error")
        return false
    end

    self._showSkillDescNode = nil       --军衔技能描述节点
    self._skillIdArr = nil              --已有军衔技能id列表

    CustomUtility:DoRes(4, true)

    CCCommonUtils:setButtonTitle(self.ui.m_btnPrizeShow, _lang("684942"))
    CCCommonUtils:setButtonTitle(self.ui.m_btnMoreSkill, _lang("171027"))
    self.ui.m_btnMoreSkill:setVisible(FunOpenController:isShow("fun_mrRedeem"))
    if CCCommonUtils:isIosAndroidPad() then
        local ccbScale = self.ui.nodeccb:getScale()
        self.ui.m_allbackSprite:setScaleX(2.5 / ccbScale)
    end

    local m_info = GlobalData:call("shared"):getProperty("playerInfo")
    local picSize = 160

    -- local bg = CCLoadSprite:call("createSprite", "daily-icon_kuang4.png")
    -- local clip = ClipWithShapeNode:call("create")
    -- clip:call("setStencil", bg)
    -- clip:call("setAlphaThreshold", 0.1)
    -- clip:call("setInverted", true)
    -- self.clipNode = clip
    -- local headSize = self.ui.m_playerHeadNode:getContentSize()
    -- self.clipNode:setPosition(cc.p(headSize.width/2, headSize.height/2))
    -- self.ui.m_playerHeadNode:addChild(self.clipNode)
    
    local pic = CCLoadSprite:createSprite(m_info:call("getPic"), CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    if (pic) then
        self.ui.m_playerHeadNode:addChild(pic)
        pic:setScale(picSize/pic:getContentSize().width)
        pic:setPosition(cc.p(picSize/2, picSize/2))
    end
    local m_headImgNode = HFHeadImgNode:call("create")
    if (m_info:call("isUseCustomPic")) then
        m_headImgNode:call("initHeadImgUrl2", self.ui.m_playerHeadNode, m_info:call("getCustomPicUrl"), 1.0, picSize, true, cc.p(picSize/2, picSize/2))
        -- m_headImgNode:call("initHeadImgUrl2", self.clipNode, m_info:call("getCustomPicUrl"), 1.0, picSize, true)
    end
    self.descPanel=nil

    self.pertcentLabel = cc.LabelTTF:create()
    self.pertcentLabel:setColor(cc.c3b(223, 212, 193))
    self.pertcentLabel:setFontSize(24)
    local x, y = self.ui.m_expRight:getPosition()
    local par = self.ui.m_expRight:getParent()
    self.pertcentLabel:setPosition(x, y)
    par:addChild(self.pertcentLabel)

    self:requestData()

    self.ui.m_armedSkill:setString(_lang("171026"))
    self.ui.m_armedSkillNone:setString(_lang("171074"))
    self.ui.m_armedSkillNone:setVisible(false)
    self.ui.m_armedEffectNone:setString(_lang("171073"))
    self.ui.m_armedEffectNone:setVisible(false)

    self.ui.m_civilizationLevel:setColor(CivilizationController:getCivilizationColorByType(CivilizationController:getCivilizationType()))
    -- self.m_civilizationLevel:setString(CivilizationController:getCivilizationNameByType(CivilizationController:getCivilizationType())..getLang("132234"))
    local curCivil = CivilizationController:getCivilizationType()
    if curCivil == 1 then 
        self.ui.m_civilizationLevel:setString(getLang("165474"))
    elseif curCivil == 2 then 
        self.ui.m_civilizationLevel:setString(getLang("165475"))
    elseif curCivil == 3 then
        self.ui.m_civilizationLevel:setString(getLang("165476"))
    elseif curCivil == 4 then
        self.ui.m_civilizationLevel:setString(getLang("165497"))
    elseif curCivil == 5 then
        self.ui.m_civilizationLevel:setString(getLang("670456"))
    end
    -- registerTouchHandler(self)

    if CivilizationController:getCivilizationType() == 1 then
        self.ui.m_skillButton1:setEnabled(false)
    elseif CivilizationController:getCivilizationType() == 2 then
        self.ui.m_skillButton2:setEnabled(false)
    elseif CivilizationController:getCivilizationType() == 3 then
        self.ui.m_skillButton3:setEnabled(false)
    elseif CivilizationController:getCivilizationType() == 4 then 
        self.ui.m_skillButton4:setEnabled(false)
    elseif CivilizationController:getCivilizationType() == 5 then 
        self.ui.m_skillButton5:setEnabled(false)
    end

    --滑动的文明按钮
    self:addScrollBtns()

    --文明增益说明
    self:addEffectDescScroll()

    --滑动的军衔技能
    self:addSkillScrollView()
    
    return true
end

function ArmedStateNewView:addScrollBtns()
    local scrollView = cc.ScrollView:create(self.ui.m_scrollNode:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
    self.ui.m_scrollNode:addChild(scrollView)
    self._buttonScrollView = scrollView

    local scrollLayer = cc.Layer:create()
    scrollLayer:ignoreAnchorPointForPosition(true)
    scrollLayer:setContentSize(cc.size(960, self.ui.m_scrollNode:getContentSize().width))
    scrollLayer:setPosition(cc.p(0, 0))
    self._buttonScrollView:setContainer(scrollLayer)

    self.ui.m_skillButton1:removeFromParent()
    self.ui.m_skillButton1:setSwallowsTouches(false)
    CCCommonUtils:setButtonTitle(self.ui.m_skillButton1,getLang("165480"))
    scrollLayer:addChild(self.ui.m_skillButton1)
    self.ui.m_skillButton2:removeFromParent()
    self.ui.m_skillButton2:setSwallowsTouches(false)
    CCCommonUtils:setButtonTitle(self.ui.m_skillButton2,getLang("165482"))
    scrollLayer:addChild(self.ui.m_skillButton2)
    self.ui.m_skillButton3:setSwallowsTouches(false)
    self.ui.m_skillButton3:removeFromParent()
    CCCommonUtils:setButtonTitle(self.ui.m_skillButton3,getLang("165481"))
    scrollLayer:addChild(self.ui.m_skillButton3)
    self.ui.m_skillButton4:setSwallowsTouches(false)
    self.ui.m_skillButton4:removeFromParent()
    scrollLayer:addChild(self.ui.m_skillButton4)
    CCCommonUtils:setButtonTitle(self.ui.m_skillButton4,getLang("165498"))
    self.ui.m_skillButton5:setSwallowsTouches(false)
    self.ui.m_skillButton5:removeFromParent()
    scrollLayer:addChild(self.ui.m_skillButton5)
    CCCommonUtils:setButtonTitle(self.ui.m_skillButton5,getLang("670458"))

    --选中tab超出显示范围时处理
    local buttonIndex = CivilizationController:getCivilizationType()
    local buttonWidth = self.ui.m_skillButton2:getPositionX() - self.ui.m_skillButton1:getPositionX()
    if buttonIndex * buttonWidth > self.ui.m_scrollNode:getContentSize().width then
        scrollLayer:setPositionX(self.ui.m_scrollNode:getContentSize().width - buttonIndex * buttonWidth)
    end
end

function ArmedStateNewView:addEffectDescScroll()
    self._descScrollView = cc.ScrollView:create(self.ui.m_descPanel:getContentSize())
    self._descScrollView:setClippingToBounds(true)
    self._descScrollView:setBounceable(true)
    self._descScrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_descPanel:addChild(self._descScrollView)
    self._descScrollLayer = cc.Layer:create()
    self._descScrollLayer:ignoreAnchorPointForPosition(true)
    self._descScrollLayer:setAnchorPoint(cc.p(0, 0))
    self._descScrollView:addChild(self._descScrollLayer)
end

function ArmedStateNewView:addSkillScrollView()
    local scrollView = cc.ScrollView:create(self.ui.m_skillScrollPanel:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
    self.ui.m_skillScrollPanel:addChild(scrollView)
    self._skillScrollView = scrollView

    local scrollLayer = cc.Layer:create()
    scrollLayer:ignoreAnchorPointForPosition(true)
    scrollLayer:setPosition(cc.p(0, 0))
    self._skillScrollView:setContainer(scrollLayer)
    self._skillScrollLayer = scrollLayer
end

function ArmedStateNewView:requestData()
    self.lastRanking = nil
    self.resetTimeStamp = nil
    GameController:call("getInstance"):call("showWaitInterface")
    local ArmedCommand = Drequire("game.command.ArmedCommand")
    local function laFunc(dictTable, dict)
        -- dump(dictTable, "dictTable")
        self:getDataCallBack(dictTable, dict)
    end
    local cmd = ArmedCommand:create(MILITARY_RANK_INFO, laFunc)
    cmd:sendAndRelease()
end

function ArmedStateNewView:getDataCallBack(dictTable, dict) --void|CCObject*
    --在机制上，success的返回才会走到这，原C中也并未对fail进行处理。
    GameController:call("getInstance"):call("removeWaitInterface")
    local info = dict
    ArmedRankController:call("getInstance"):call("updateArmedRankData", info)
    self.lastRanking = dictTable["lastRanking"]
    self.armedExp = dictTable["rankingExp"]
    self.armedExpMax = dictTable["nextRankExp"]
    self.resetTimeStamp = GlobalData:call("changeTime", dictTable["clearTime"] / 1000)
    self.m_thisWeekHonor = {
        value = "0",
        isMax = false
    }
    if dictTable.thisWeekHonor then
        self.m_thisWeekHonor.value = dictTable.thisWeekHonor
        self.m_thisWeekHonor.isMax = dictTable.isMaxWeekHonor ~= "0"
    end
    --self.resetTimeStamp = LuaController:call("getWorldTime") + 10
    local awardArr = dictTable["awardArr"]
    self:onEnterFrame()
    self:updateView(awardArr)
end

function ArmedStateNewView:getEffectDataCallBack(dictTable, dict)
    GameController:call("getInstance"):call("removeWaitInterface")

    -- auto info = dynamic_cast<CCDictionary*>(ret:getData())
    local arc = ArmedRankController:call("getInstance")
    local armedInfo = arc:call("getArmedRankInfo")
    local level = armedInfo:call("getLevel")
    self.ui.m_armedName:setString(ArmedRankControllerInLua:getArmedLevelName(level))
    if (level > 0) then
        self.ui.m_armedIcon:setSpriteFrame(CCLoadSprite:call("getSF", ArmedRankController:call("getArmedLevelIcon", level)))
    else
        self.ui.m_armedLevel:setVisible(false)
        self.ui.m_armedIcon:setVisible(false)
    end
    
    local info = dictTable
    local haveSkill = false
    local skillArr = info["skillArr"]
    if (skillArr) then
        self._skillIdArr = skillArr
        self:updateSkillScorllView(skillArr)
        haveSkill = skillArr ~= nil and #skillArr > 0
    end

    self.ui.m_armedSkillNone:setVisible(not haveSkill)


    local haveBuff = false

    if (info["statusArr"]) then
        local buffArr = info["statusArr"]
        local count = #buffArr
        local gap = 0      --两段文字间距(一个buff一段)
        local curHeight = 0
        local viewHeight = self._descScrollView:getViewSize().height
        self._descScrollLayer:removeAllChildren()

        local array = {}
        for i = count, 1, -1 do
            local dic = buffArr[i] --dictTable
            local key = tostring(dic["statusId"])
            local effectInfo = arc:call("getEffectInfoByStatus", key)
            local descFinal = effectInfo:call("getDescFinal")
            MyPrint("key effectInfo descFinal",key,effectInfo,descFinal)
            if descFinal ~= "" then
                haveBuff = true
            end
            
            local label = cc.LabelTTF:create()
            -- local label = cc.Marquee:createEasy(descFinal, {x=0, y=0, width=600, height=18}, 18, 8)
            label:setAnchorPoint(0.5, 0)
            label:setFontSize(18)
            label:setString(descFinal)
            label:setPosition(320, curHeight)
            self._descScrollLayer:addChild(label)

            curHeight = curHeight + label:getContentSize().height + gap

            table.insert(array, label)
        end

        if curHeight < viewHeight then
            local start_y = (viewHeight - curHeight) / 2
            for index, value in ipairs(array) do
                value:setPositionY(start_y)
                start_y = start_y + value:getContentSize().height + gap
            end
            curHeight = viewHeight
        end

        self._descScrollView:setContentSize(640, curHeight)
        self._descScrollView:setContentOffset(cc.p(0, viewHeight - curHeight))
        self._descScrollView:updateInset()
    end
    
    self.ui.m_armedEffectNone:setVisible(not haveBuff)
end

function ArmedStateNewView:updateView(awardArr) --void|CCArray*/arrayTable
    local armedInfo = ArmedRankController:call("getInstance"):call("getArmedRankInfo") --ArmedRankInfo
    
    local level = armedInfo:call("getLevel")

    self.ui.m_armedPoint:setString(_lang_1("171017", tostring(armedInfo:call("getArmedPoint"))))
    self.ui.m_armedHonor:setString(_lang_1("171018", tostring(armedInfo:call("getArmedHonor"))))
    self.ui.m_armedPointLW:setString(_lang_1("171020", tostring(armedInfo:call("getArmedPointLastWeek"))))
    if self.m_thisWeekHonor.isMax then
        self.ui.m_armedHonorMax:setString(_lang_1("684940", self.m_thisWeekHonor.value)..getLang("684941"))
    else
        self.ui.m_armedHonorMax:setString(_lang_1("684940", self.m_thisWeekHonor.value))
    end

    local armedRankLW = armedInfo:call("getArmedRankLastWeek")
    if (armedRankLW <= 0) then
        self.ui.m_armedRankLW:setString(_lang_1("171019", _lang("171172")))
    else
        self.ui.m_armedRankLW:setString(_lang_1("171019", tostring(armedRankLW)))
    end
    
    if (level>0) then
        -- self.ui.m_armedName:setString(ArmedRankController:call("getArmedLevelName", level))
        self.ui.m_armedName:setString(ArmedRankControllerInLua:getArmedLevelName(level))
        self.ui.m_armedIcon:setSpriteFrame(CCLoadSprite:call("getSF", ArmedRankController:call("getArmedLevelIcon", level)))
    else
        self.ui.m_armedName:setVisible(false)
        self.ui.m_armedIcon:setVisible(false)
    end
    if (awardArr==nil) then
        return
    end
    
    local expScale = armedInfo:call("getArmedExpPercent")
    if (expScale <= 0.5) then
        self.ui.m_expRight:setScaleX(0)
        self.ui.m_expLeft:setScaleX(expScale*2)
    else
        self.ui.m_expLeft:setScaleX(1)
        self.ui.m_expRight:setScaleX((expScale-0.5)*2)
    end
    
    self.armedExp = tonumber(self.armedExp) or 0
    self.armedExpMax = tonumber(self.armedExpMax) or 1
    --超过最大值显示max
    if self.armedExp >= self.armedExpMax then
        self.pertcentLabel:setString(getLang("169814"))
    else
        self.pertcentLabel:setString(self.armedExp .. "/" .. self.armedExpMax) 
    end

    self.ui.m_civilizationLevel:setString(CivilizationController:getCivilizationNameByType(CivilizationController:getCivilizationType())..getLang("132234"))
end


function ArmedStateNewView:updateSkillScorllView(dataArr) --arrayT
    self._skillScrollLayer:removeAllChildren()
    if (dataArr==nil) then
        return
    end

    local viewSize = self._skillScrollView:getViewSize()
    local rewardHeight = 0
    local ArmedSkillEffectCell = Drequire("game.MilitaryRank.ArmedSkillEffectCell")
    local count = #dataArr
    for i = 0, count - 1, 1 do
        local skillId =  dataArr[i + 1] --__String*?
        local cell = ArmedSkillEffectCell:create(tostring(skillId))
        cell:setScale(0.9)
        self._skillScrollLayer:addChild(cell)
        local posX = 5
        local posY = rewardHeight
        rewardHeight = rewardHeight + cell:getContentSize().height - 30
        cell:setPosition(cc.p(posX, posY))
    end
    self._skillScrollLayer:setContentSize(cc.size(viewSize.width, rewardHeight))
    self._skillScrollLayer:setPosition(cc.p(0, viewSize.height - rewardHeight))
    self._skillScrollView:updateInset()
end

function ArmedStateNewView:onTouchBegan(x, y)
    if (self.ui.m_pskillDescNode) then
        self.ui.m_pskillDescNode:setVisible(false)
    end
    self.startPoint = cc.p(x, y)
    return true
end

function ArmedStateNewView:onTouchEnded(x, y)
    if not isTouchTriggered(x, y, self.startPoint) then
        return
    end
    for index, skillNode in ipairs(self._skillNodeList) do
        if (skillNode:getParent()~=nil) then
            local nodePoint = skillNode:getParent():convertToNodeSpace(cc.p(x, y))
            if cc.rectContainsPoint(skillNode:getBoundingBox(), nodePoint) then
                worldPointX = skillNode:convertToWorldSpace(cc.p(skillNode:getContentSize().width / 2, 0)).x
                self:showSkillDesc(skillNode:getTag(), worldPointX)
                break
            end
        end
    end
end

function ArmedStateNewView:onPrizeShowClick(pSender, event)
    local ArmedPrizeNewView = Drequire("game.MilitaryRank.ArmedPrizeNewView")
    PopupViewController:addPopupView(ArmedPrizeNewView:create(false))
end

function ArmedStateNewView:onHelpBtnClick(pSender, event)
    FaqHelper:call("getInstance"):call("showSingleFAQ", "45234")
end

function ArmedStateNewView:onSkillButton1Click(pSender, event)
    self.ui.m_skillButton1:setEnabled(false)
    self.ui.m_skillButton2:setEnabled(true)
    self.ui.m_skillButton3:setEnabled(true)
    self.ui.m_skillButton4:setEnabled(true)
    self.ui.m_skillButton5:setEnabled(true)
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getEffectDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, 1, laFunc)
    cmd:sendAndRelease()
end

function ArmedStateNewView:onSkillButton2Click(pSender, event)
    self.ui.m_skillButton1:setEnabled(true)
    self.ui.m_skillButton2:setEnabled(false)
    self.ui.m_skillButton3:setEnabled(true)
    self.ui.m_skillButton4:setEnabled(true)
    self.ui.m_skillButton5:setEnabled(true)
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getEffectDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, 2, laFunc)
    cmd:sendAndRelease()
end

function ArmedStateNewView:onSkillButton3Click(pSender, event)
    self.ui.m_skillButton1:setEnabled(true)
    self.ui.m_skillButton2:setEnabled(true)
    self.ui.m_skillButton3:setEnabled(false)
    self.ui.m_skillButton4:setEnabled(true)
    self.ui.m_skillButton5:setEnabled(true)
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getEffectDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, 3, laFunc)
    cmd:sendAndRelease()
end

function ArmedStateNewView:onSkillButton4Click(pSender, event)
    if not CCCommonUtilsForLua:isFunOpenByKey("wr_rank_on") then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("103073")) -- 敬请期待
        return
    end
    self.ui.m_skillButton1:setEnabled(true)
    self.ui.m_skillButton2:setEnabled(true)
    self.ui.m_skillButton3:setEnabled(true)
    self.ui.m_skillButton4:setEnabled(false)
    self.ui.m_skillButton5:setEnabled(true)
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getEffectDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, 4, laFunc)
    cmd:sendAndRelease()
end

function ArmedStateNewView:onSkillButton5Click(pSender, event)
    if not CCCommonUtilsForLua:isFunOpenByKey("wr_rank_on") then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("103073")) -- 敬请期待
        return
    end
    self.ui.m_skillButton1:setEnabled(true)
    self.ui.m_skillButton2:setEnabled(true)
    self.ui.m_skillButton3:setEnabled(true)
    self.ui.m_skillButton4:setEnabled(true)
    self.ui.m_skillButton5:setEnabled(false)
    local ArmedEffectCommand = Drequire("game.command.ArmedEffectCommand")
    local function laFunc(dictTable, dict)
        self:getEffectDataCallBack(dictTable, dict)
    end
    local cmd = ArmedEffectCommand:create(MILITARY_RANK_EFFECT, 5, laFunc)
    cmd:sendAndRelease()
end

function ArmedStateNewView:onInfoClick(pSender, event)
    local ArmedPrizeNewView = Drequire("game.MilitaryRank.ArmedPrizeNewView")
    PopupViewController:addPopupView(ArmedPrizeNewView:create(true))
end

function ArmedStateNewView:onMoreSkillClick(pSender, event)
    if FunOpenController:isUnlock("fun_mrRedeem", true) and CCCommonUtilsForLua:isFunOpenByKey("wr_skill_on") then
        local enterView = myRequire("game.MilitaryRank.ArmedItemsShopEnterView")
        PopupViewController:call("addPopupInView", enterView.create())
    else
        LuaController:flyHint("", "", getLang("137782"))
    end
end

function ArmedStateNewView:showSkillDesc(skillId, worldPointX)
    local skillDic = ArmedRankController:call("getInstance"):call("getArmedSkillDic") --dict*
    local skillInfo = skillDic:objectForKey(skillId) --ArmedSkillInfo*
    
    if skillInfo then
        self.ui.m_pskillDescNode:setVisible(true)
        self.ui.m_skillLevelLbl:setString("LV." .. skillInfo:call("getLevel"))
        self.ui.m_skillNameLbl:setString(skillInfo:call("getName"))
        self.ui.m_skillDescLbl:setString(skillInfo:call("getDesc"))
        local arrowPosX = self.ui.m_pskillDescNode:convertToNodeSpace(cc.p(worldPointX, 0)).x

        if arrowPosX < 5 then
            arrowPosX = 5
        elseif arrowPosX > self.ui.m_pskillDescNode:getContentSize().width - 5 then
            arrowPosX = self.ui.m_pskillDescNode:getContentSize().width - 5
        end

        self.ui.m_skillDescArrow:setPositionX(arrowPosX)
    end
end

return ArmedStateNewView
