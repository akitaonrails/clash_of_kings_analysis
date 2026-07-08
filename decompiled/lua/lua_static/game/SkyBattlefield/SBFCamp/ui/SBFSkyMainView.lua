local SBFSkyMainView = class("SBFSkyMainView",  function ( )
    return PopupBaseView:create()
end)

local ccud = cc.UserDefault:getInstance()

local SkyBattlefieldController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()
local SBFCController = require("game.SkyBattlefield.SBFCamp.controler.SBFCController").getInstance()
local camp_flag = {"tiankongzhanchang37","tiankongzhanchang38","tiankongzhanchang39","tiankongzhanchang40"}
local angle = {"zhanchangzhujiemian01","zhanchangzhujiemian02","zhanchangzhujiemian03","zhanchangzhujiemian04"}
function SBFSkyMainView:create()
	CCLoadSprite:call("loadDynamicResourceByName", "PVE2023_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face")
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_face2")
    local view = SBFSkyMainView.new()
    Drequire("game.SkyBattlefield.SBFCamp.ui.SBFSkyMainView_ui"):create(view, 1)
    
    if view:initView() then
       return view
    end
end
function  SBFSkyMainView:ctor()
  
end
-- initView -- 初始化视图
function SBFSkyMainView:initView()
    return true
end


function SBFSkyMainView:updateChangeRedPoint()

    local isRedPoint = SBFCController:updateChangeRedPoint()
     
   self.ui.m_pSpriteChangeRed:setVisible(isRedPoint > 0)
    
end 
function SBFSkyMainView:onEnter()
    self.hasInit = false
    UIComponent:call("showPopupView", 1)
    self.ui.m_titleTxt:setString(getLang("52661001"))
    --self.ui.m_desLabel:setString(getLang("52661029"))
	registerScriptObserver(self, self.showView, "ON_CAMP_STAGE_INFO_BACK")
    registerScriptObserver(self, self.refreshCampData, "skyFightHandler.battleFieldRank")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self.m_campCtrl = SBFCampCtrl.getInstance()

    self.ui.m_campRankNode:setVisible(false)
    self.ui.m_battleRankNode:setVisible(false)
    self.ui.m_campNode:setVisible(false)
    self:showView()
    
     if CCCommonUtilsForLua:isFunOpenByKey("sky_fight_s5") and  self.m_campCtrl:isRRPeriod_ChangeCamp() then --展示个按钮 然后去换阵营 
        gNotifierCenter:listen("switchCampView_campChangeLog",self.updateChangeRedPoint, self)
        self.m_campCtrl:requestCampChangeLog()
     end
 
end

function SBFSkyMainView:onExit()
    --gNotifierCenter:ignoreScope(self)
    unregisterScriptObserver(self, "ON_CAMP_STAGE_INFO_BACK")
    unregisterScriptObserver(self, "skyFightHandler.battleFieldRank")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    if self.m_enterStartId then
        self:getScheduler():unscheduleScriptEntry(self.m_enterStartId)
    end
    
    if CCCommonUtilsForLua:isFunOpenByKey("sky_fight_s5") and  self.m_campCtrl:isRRPeriod_ChangeCamp() then
        gNotifierCenter:ignore("switchCampView_campChangeLog",self.updateChangeRedPoint, self)
    end
   
end

function SBFSkyMainView:inOpenSingUp()
    return CCCommonUtilsForLua:isFunOpenByKey("sky_fight_s5") and self.m_campCtrl:isRRPeriod_SingUp() and self.m_campCtrl.m_cId < 0
end 
function SBFSkyMainView:showView()
    local subFSM = self.m_campCtrl.m_subFSM
    if self.m_campCtrl.m_curMainFSM == SkyMainStageType.SKY_SETTLEMENT then
        subFSM = SkyStageType.SKY_SEASON
    end
    local curStage = self.m_campCtrl:getDetailById(subFSM)
    if curStage == nil then
        return
    end
    self.ui.m_timeDes:setString(getLang("52661294"))
    self.ui.m_campSelect:setVisible(false)
    self.ui.m_teamNode:setVisible(false)
    self.ui.m_desNode:setVisible(false)
    self.ui.m_illustrateDode1:setVisible( false)
    self.ui.m_illustrateDode2:setVisible( false)
    self.ui.m_battleChangeNode:setVisible(false)
    self:upSelectBtnEnable(true)
    --self.ui.m_desLabel:setString(getLang("52661029"))
    --self.ui.m_resultLabel:setString(getLang("52661029"))
    self.ui.m_resultNode:setVisible(self.m_campCtrl.m_curMainFSM == SkyMainStageType.SKY_SETTLEMENT)
    local illustrateDes = getLang("52661029")

     -- 战斗期间的入口
    local season_end = self.m_campCtrl.m_curMainFSM == SkyMainStageType.SKY_SETTLEMENT
    self.ui.m_campRankNode:setVisible(self.m_campCtrl.m_subFSM >= SkyStageType.SKY_ELECT or season_end)
    self.ui.m_battleRankNode:setVisible(self.m_campCtrl.m_subFSM >= SkyStageType.SKY_RESET or season_end)
    self.ui.m_campNode:setVisible(self.m_campCtrl.m_subFSM >= SkyStageType.SKY_ELECT or season_end)
    self.ui.m_shopNode:setVisible(self.m_campCtrl.m_subFSM > SkyStageType.SKY_ELECT or season_end)

    -- 关闭期
	if self.m_campCtrl.m_curMainFSM == SkyMainStageType.SKY_MAIN_OFF then 

    -- 匹配期
	elseif self.m_campCtrl.m_curMainFSM == SkyMainStageType.SKY_MATCH then 
        -- 报名阶段
        -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_stageBtn, getLang(curStage.name))
		if self.m_campCtrl.m_subFSM == SkyStageType.SKY_REGISTRATION or self.m_campCtrl.m_subFSM == SkyStageType.SKY_COMPENSATE then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_campSelect,getLang("52661030"))
        -- 公示阶段
        elseif self.m_campCtrl.m_subFSM == SkyStageType.SKY_PUBLICITY then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_campSelect,getLang("52661309"))
        -- 选举阶段
        elseif self.m_campCtrl.m_subFSM == SkyStageType.SKY_ELECT then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_campSelect, getLang("52661031"))
            --self.ui.m_desLabel:setString(getLang("52661157"))
            illustrateDes = getLang("52661157")
		end
        self.ui.m_desNode:setVisible(true)
        self.ui.m_campSelect:setVisible(true)
        self.ui.m_illustrateDode1:setVisible( true)
    -- 战斗期
	elseif	self.m_campCtrl.m_curMainFSM == SkyMainStageType.SKY_FIGHT then 

        if self:inOpenSingUp() then
       -- if true  then  
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_campSelect,getLang("360469"))
             self.ui.m_desNode:setVisible(true)
            self.ui.m_campSelect:setVisible(true)
            self.ui.m_illustrateDode1:setVisible( true)   

            self.ui.m_campRankNode:setVisible(false)
            self.ui.m_battleRankNode:setVisible(false)
            self.ui.m_campNode:setVisible(false)
            self.ui.m_shopNode:setVisible(false)
            illustrateDes = getLang("360468")

        else 
                local des = getLang("52661032")
                if SkyBattlefieldController:isSkyBattlefield() then
                    des = getLang("52661033")
                end
                CCCommonUtilsForLua:setButtonTitle(self.ui.m_campSelect, des)
                self.ui.m_teamNode:setVisible(true)
                self:showCampData()
                self.ui.m_campSelect:setVisible(true)

                if CCCommonUtilsForLua:isFunOpenByKey("sky_fight_s5") and  self.m_campCtrl:isRRPeriod_ChangeCamp() then --展示个按钮 然后去换阵营 
                    self.ui.m_battleChangeNode:setVisible(true)
                end
        end 
     
    -- 结算期
	elseif self.m_campCtrl.m_curMainFSM == SkyMainStageType.SKY_SETTLEMENT then 
     
	end
    -- 赛季展示
    if self.m_campCtrl.m_curMainFSM == SkyMainStageType.SKY_SETTLEMENT then
        resultDes = self:seasonShow()
        self.ui.m_illustrateDode2:setVisible(true)
    end
    -- 休息、结算阶段 不可点击
    if (subFSM == SkyStageType.SKY_RESET or subFSM == SkyStageType.SKY_RESET_2 or subFSM == SkyStageType.SKY_RESULT)
    and not SkyBattlefieldController:isSkyBattlefield() then
        
       if   self:inOpenSingUp() then 
         self:upSelectBtnEnable(true)
       else 
         self:upSelectBtnEnable(false)
       end 
       
    end
    -- 日常阶段进入游戏 需要一个倒计时
    if subFSM == SkyStageType.SKY_DAILY or subFSM == SkyStageType.SKY_DAILY_2 then
        self.m_enterTime = self.m_campCtrl.m_enterSTime/1000
        self:checkEnterTime()
    end

    -- 计算倒计时
    self.m_time =  self.m_campCtrl:getStageEndTime(curStage.stage)
    
    if  self:inOpenSingUp() then 
        self.ui.m_stageName:setString(getLang("360467"))
        self.m_time = self.m_campCtrl.resetSignUpTime/1000
    else 
         self.ui.m_stageName:setString(getLang(curStage.name))
    end 

    self.hasInit = true
    self:update()
   
    local size = cc.size(self.ui.m_timeDes:getContentSize().width + self.ui.m_timeLbl:getContentSize().width,25)
    self.ui.m_timeNode:setContentSize(size)
    self.ui.m_timeDes:setPositionX(0)
    self.ui.m_timeLbl:setPositionX(self.ui.m_timeDes:getContentSize().width)

   
    -- 报名期间描述
    
    self.ui.m_campLab:setString(getLang("52661034"))
    self.ui.m_stage:setString(getLang("52661028"))
    self.ui.m_battleRankLab:setString(getLang("52661036"))
    self.ui.m_campRankLab:setString(getLang("52661035"))
    self.ui.m_loopLbl:setString(getLang("52661026",self.m_campCtrl.m_loop))

    if self.m_campCtrl.m_subFSM < SkyStageType.SKY_RESET then
        self.ui.m_loopLbl:setVisible(false)
        self.ui.m_stageName:setPositionY(self.ui.m_loopLbl:getPositionY() - 10)
    end
   
    self.ui.m_illustrateDode2:removeAllChildren()
    self.ui.m_illustrateDode1:removeAllChildren()
    if self.ui.m_illustrateDode2:isVisible() then
        --self:showIllustrate(self.ui.m_illustrateDode2,resultDes,cc.c3b(77,99,117))

    elseif self.ui.m_illustrateDode1:isVisible() then
        self:showIllustrate(self.ui.m_illustrateDode1,illustrateDes,cc.c3b(254,254,254)) 
    end
end
-- 日常阶段 进入游戏倒计时
function SBFSkyMainView:checkEnterTime()
    if self.m_enterTime then
        self.m_enterStartId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateETime(dt) end, 1, false)
        self:upSelectBtnEnable(false)
        self:updateETime()
    end
end
-- 展示阵营数据
function SBFSkyMainView:showCampData()
    local bg = {"zhanchangzhujiemian07","zhanchangzhujiemian09","zhanchangzhujiemian08","zhanchangzhujiemian06"}
    local flag = {"tiankongzhanchangbuchong09","tiankongzhanchangbuchong08","tiankongzhanchangbuchong10","tiankongzhanchangbuchong11"}
    local campData = self.m_campCtrl.m_allCampData
    local data = {}
    for k, v in pairs(campData) do
        if tonumber(v.cId) == self.m_campCtrl.m_cId then
            data = v
        end
        local side = tonumber(v.side)
        local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(v.angelType)+1))
        self.ui["m_campFlagSp"..side]:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.flag..".png"))
        self.ui["m_campTitleBg"..side]:setSpriteFrame(CCLoadSprite:call("loadResource", bg[side]..".png"))

        if self.ui["m_campTitleBg"..side]:getChildByTag(999) then 
            self.ui["m_campTitleBg"..side]:getChildByTag(999):removeFromParent()
        end 
        local name = v.name == "" and getLang("52661034")..v.campCoding or getLang(v.name)
        local campName = SBFCampCtrl.getInstance():getCampName(v,v.angelType)
        self.ui["m_campName"..side]:setString(campName)
    end
    if table.isNilOrEmpty(data) then
        return
    end
    local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(tonumber(data.angelType)+1))
    self.ui.m_angleBg:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.angle_zhujiemian..".png"))
    local campName = SBFCampCtrl.getInstance():getCampName(data,data.angelType)
    self.ui.m_myCampName:setString(getLang("52661080",data.area))

    local iconSpr = CCLoadSprite:createSprite(flag[tonumber(data.side)]..".png")
    iconSpr:setScale(0.7)
    iconSpr:setPosition(cc.p(40,30))
    iconSpr:setTag(999)
    self.ui["m_campTitleBg"..data.side]:addChild(iconSpr)
    --self.ui.m_myCampTitleBg:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.angle_zhujiemian..".png"))
end

function SBFSkyMainView:seasonShow()
    local resultLab = ""
    local title_bg = {"zhanchangjiesuan05","zhanchangjiesuan07","zhanchangjiesuan06","zhanchangjiesuan08"}
    local data = self.m_campCtrl.m_firstRank
    local angelType = tonumber(data.angelType) + 1
    local campName = SBFCampCtrl.getInstance():getCampName(data,data.angelType)
    self.ui.m_winName:setString(campName)
    local angleInfo = SBFCampCtrl.getInstance():getSkyAngleByType(tostring(angelType))
    if angleInfo == nil then
        return ""
    end
    self.ui.m_angleBg1:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.angle_zhujiemian..".png"))
    resultLab = getLang("52661037",campName,getLang(angleInfo.title))
    self.ui.m_resultLabel:setString(resultLab)
    self.ui.m_resultLabel:setColor(cc.c3b(77,99,117))
    self.ui.m_campFlagSp:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.flag..".png"))
    self.ui.m_campJiesuanBg:setSpriteFrame(CCLoadSprite:call("loadResource", angleInfo.camp_jiesuan_bg..".png"))
    self.ui.m_campJiesuanBg:setContentSize(cc.size(300,50))
    return resultLab
end

function SBFSkyMainView:updateETime()
    local curTime = getTimeStamp()    
    if curTime >= self.m_enterTime then
        self:upSelectBtnEnable(true)
        self.ui.m_enterStartLab:setString("")
        self:getScheduler():unscheduleScriptEntry(self.m_enterStartId)
        return
    elseif curTime < self.m_enterTime then
        self.ui.m_enterStartLab:setString(getLang("52661419")..format_time(self.m_enterTime - curTime))
    end
    
end

function SBFSkyMainView:upSelectBtnEnable(enabled)
    self.ui.m_campSelect:setEnabled(enabled)
end

function SBFSkyMainView:update()
    if not self.hasInit then
        return
    end
    local curTime = getTimeStamp()    
    if curTime >= self.m_time then
        -- 本轮结束
        self.hasInit = false
        --SBFCampCtrl.getInstance():reqCampStageInfo({})
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        --self:call("closeSelf")
        return
    elseif curTime < self.m_time then
        -- 剩余时间
       
        self.ui.m_timeLbl:setString(format_time(self.m_time - curTime))
    end
end
-- 阵营选择、选举
function SBFSkyMainView:onCampSelect()
    if self.m_campCtrl.m_subFSM == SkyStageType.SKY_REGISTRATION or self.m_campCtrl.m_subFSM == SkyStageType.SKY_PUBLICITY or self.m_campCtrl.m_subFSM == SkyStageType.SKY_COMPENSATE  then
        self.m_campCtrl:reqAngelCamp("")
    elseif self.m_campCtrl.m_subFSM == SkyStageType.SKY_ELECT then
        self.m_campCtrl:reqLeaderElection()
    elseif self.m_campCtrl.m_subFSM == SkyStageType.SKY_DAILY or self.m_campCtrl.m_curMainFSM == SkyMainStageType.SKY_FIGHT then
        -- 离开战场

         if self:inOpenSingUp()  then
              self.m_campCtrl:reqAngelCamp("")
         else  
                if SkyBattlefieldController:isSkyBattlefield() then 
                    local function callfunc()
                        self:leaveNationalWarServer()
                    end  
                    local YesNoDialog3 = Drequire('game.CommonPopup.YesNoDialog3')
                    local view = YesNoDialog3.create("", getLang("52525437",self.m_campCtrl.m_resetEnterTime), callfunc, {oneBtnOK = false})      	
                    PopupViewController:addPopupView(view)
                
                else 
                    SkyBattlefieldController:enterSkyBattlefieldServer()
                end
            end 
       
    end

    --self.m_campCtrl:reqScienceInfo()
end
-- 离开战场
function SBFSkyMainView:leaveNationalWarServer()
    SkyBattlefieldController:leaveNationalWarServer()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local battlefieldCampId = playerInfo:getProperty("battlefieldCampId")
    local battlefieldOfficial = playerInfo:getProperty("battlefieldOfficial")
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    CCCommonUtilsForLua:call("accessBattlefieldChatServer",2,tonumber(serverType), battlefieldCampId,battlefieldOfficial)
end
-- 说明
function SBFSkyMainView:showIllustrate(listNode,des,color)
  
    local _scrollView = cc.ScrollView:create()
    local viewSize = listNode:getContentSize()
    _scrollView:setViewSize(viewSize)
	_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    _scrollView:ignoreAnchorPointForPosition(true)
    _scrollView:setClippingToBounds(true)
    _scrollView:setBounceable(true)
    listNode:addChild(_scrollView) 
	
	local label = cc.Label:create()
	label:setString(des)
    label:setAnchorPoint(cc.p(0, 0))
    label:setSystemFontSize(20)
	label:setPosition(0,0)
    label:setColor(color)
    label:setDimensions(600, 0)
	_scrollView:addChild(label)

    local y = label:getContentSize().height
    _scrollView:setContentSize(CCSize(viewSize.width,y ))
    _scrollView:setContentOffset(cc.p(0, viewSize.height - y ))
end

-- 阶段信息
function SBFSkyMainView:onStageClick()
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampStageView"):create()
    PopupViewController:addPopupInView(view)
end
-- 阵营排行
function SBFSkyMainView:onCampRankClick(pSender, event)
    if CCCommonUtilsForLua:isFunOpenByKey("sky_goddess_angelrank") then
        local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampRankView"):create()
        PopupViewController:addPopupInView(view)
    else
        local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampRankOldView"):create()
        PopupViewController:addPopupInView(view)
    end
   
    
end
function SBFSkyMainView:refreshCampData(ref)
	local tbl = dictToLuaTable(ref)
    if self.m_campCtrl:checkShowBattleRank() then
        local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleRankView"):create(tbl)
        PopupViewController:addPopupInView(view)
    else
       local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFBattleCurRankView"):create(tbl)
       PopupViewController:addPopupInView(view)
    end
end
-- 战场排行
function SBFSkyMainView:onBattleRankClick()
    self.m_campCtrl:reqRankData(tonumber(self.m_campCtrl.m_loop))
   

    -- 测试
    -- local ToolNumSelectView = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFChangeCampName")
    -- local view = ToolNumSelectView:create(5)
    -- PopupViewController:addPopupView(view)
    
end
-- 阵营
function SBFSkyMainView:onCampClick()
    -- local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFCampView"):create()
    -- PopupViewController:addPopupInView(view)
    SBFCampCtrl.getInstance():reqCampDetail(0)
end
-- 商店
function SBFSkyMainView:onShopClick()
    SBFCampCtrl.getInstance():reqShopData("141")
end
-- 返回
function SBFSkyMainView:onReturnButtonClick()
    PopupViewController:call("goBackPopupView")
end
-- 关闭
function SBFSkyMainView:onClickClose()
    self:call("closeSelf")
end
--阵营转换View
function SBFSkyMainView:onBattleChangeClick()
    Dprint("onBattleChangeClick")
    local view = Drequire("game.SkyBattlefield.SBFCamp.ui.SBFSwitchCampView"):create()
    PopupViewController:addPopupView(view)
end 
function SBFSkyMainView:onHelpClick(pSender, event)
    FaqHelper:call("showSingleFAQ", "45337")
end

return SBFSkyMainView
