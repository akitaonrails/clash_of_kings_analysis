--@author: mm
--@date: 2016-12-20

--pre decl
-- local math = math
-- local Drequire = Drequire
-- local Dprint = Dprint

-- local cc = cc
-- local isTouchInside = isTouchInside
-- local CC_CMDITOA = CC_CMDITOA 
-- local CC_ITOA = CC_ITOA
local CCCommonUtils = CCCommonUtilsForLua
local Dprint = MyPrint
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local ToolController = ToolController
-- local GlobalData = GlobalData
-- local CCLoadSprite = CCLoadSprite
-- local WorldResourceType = WorldResourceType
-- local tonumber = tonumber
-- local GeneralManager = GeneralManager
-- local scheduleScriptFunc = scheduleScriptFunc
-- local unscheduleScriptFunc = unscheduleScriptFunc
-- local pairs = pairs
-- local ipairs = ipairs
-- local table = table
-- local ParticleController = ParticleController
-- local PopupViewController = PopupViewController
local LinePath = Drequire("game.general.LinePath")
--local tostring = tostring
--local os = os
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

--const 
local GENERAL_SKILL_UPDATE = "generalSkillUpdate"
local GENERAL_UNLOCK_SKILL_UPDATE = "generalUnlockSkillUpdate"
local SAVE_SKILL_SUCCESS = "saveSkillSuccess"
local SAVE_SKILL_FAIL = "saveSkillFAIL"

local startX = 80
local gapX = (640 - startX * 2) / 6
local gapY = 3 * gapX

local SKILL_TAB_BTN_COUNT = 5 -- 技能组标签页数量

--class
local GeneralSkillListPopUpView = class("GeneralSkillListPopUpView",
    function()
        return PopupBaseView:create()
    end
)

--fields
GeneralSkillListPopUpView.m_info = nil -- GeneralInfo *
GeneralSkillListPopUpView.m_abilityId = nil -- std:string 
GeneralSkillListPopUpView.m_container = nil -- CCSafeObject<cc.Node> 

GeneralSkillListPopUpView.m_skillResetBtn = nil -- CCSafeObject<CCControlButton> 
GeneralSkillListPopUpView.m_nameTxt = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_bNode = nil -- CCSafeObject<cc.Node> 
GeneralSkillListPopUpView.m_expTxt = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_viewBg = nil -- CCSafeObject<CCScale9Sprite> 
GeneralSkillListPopUpView.m_tab1 = nil -- CCSafeObject<CCControlButton> 
GeneralSkillListPopUpView.m_tab2 = nil -- CCSafeObject<CCControlButton> 
GeneralSkillListPopUpView.m_tab3 = nil -- CCSafeObject<CCControlButton> 

GeneralSkillListPopUpView.m_tabTxt1 = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_tabValue1 = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_tabTxt2 = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_tabValue2 = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_tabTxt3 = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_tabValue3 = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_btnResetText = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_btnReseValue = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_parNode = nil -- CCSafeObject<cc.Node> 
GeneralSkillListPopUpView.m_bgNode = nil -- CCSafeObject<cc.Node> 
GeneralSkillListPopUpView.m_aniContainer = nil -- CCSafeObject<cc.Node> 
GeneralSkillListPopUpView.m_resetNode = nil -- CCSafeObject<cc.Node> 

GeneralSkillListPopUpView.m_scrollView = nil -- CCSafeObject<CCScrollView> 
GeneralSkillListPopUpView.m_renderTexture = nil -- CCSafeObject<CCRenderTexture> 
GeneralSkillListPopUpView.m_guideNode = nil -- CCSafeObject<Node> 
GeneralSkillListPopUpView.m_guideNode1 = nil -- CCSafeObject<Node> 

GeneralSkillListPopUpView.m_skillChangeBtn1 = nil -- CCSafeObject<CCControlButton> 
GeneralSkillListPopUpView.m_skillChangeBtn2 = nil -- CCSafeObject<CCControlButton> 
GeneralSkillListPopUpView.m_changeSkillBtn = nil -- CCSafeObject<CCControlButton> 
GeneralSkillListPopUpView.m_changeSkillNode = nil -- CCSafeObject<Node> 
GeneralSkillListPopUpView.btn_parNode = nil -- CCSafeObject<Node> 

GeneralSkillListPopUpView.m_tipsNode = nil -- CCSafeObject<Node> 

GeneralSkillListPopUpView.m_sprFlg1 = nil -- CCSafeObject<CCSprite> 
GeneralSkillListPopUpView.m_sprFlg2 = nil -- CCSafeObject<CCSprite> 
GeneralSkillListPopUpView.m_txtFlg1 = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_txtFlg2 = nil -- CCSafeObject<CCLabelIF> 
GeneralSkillListPopUpView.m_totalH = 0 -- int 
GeneralSkillListPopUpView.m_lastPoint = 0 -- int 
GeneralSkillListPopUpView.m_countNum = 0 -- int 
GeneralSkillListPopUpView.m_addH = 0 -- int 
GeneralSkillListPopUpView.skillChangeFlag = false -- bool 
GeneralSkillListPopUpView.m_skillId = nil -- std:string 
GeneralSkillListPopUpView.m_changeSkillNode = false -- bool 
GeneralSkillListPopUpView.selectMapIdx = 0 -- int 

GeneralSkillListPopUpView.m_entry_playUnLockEnd = 0
GeneralSkillListPopUpView.m_entry_playCountPoint = 0
GeneralSkillListPopUpView.superMap = nil -- std::map<int,std::map<std::string, std::map<std::string, GeneralSkillInfo*>>> 这个不记录会作死的。

--functions
function GeneralSkillListPopUpView:create(info, abilityId, skillId) --view|GeneralInfo*,str,str    
    local view = GeneralSkillListPopUpView.new()
    if view:initView(info, abilityId, skillId) == false then
        return nil
    end
    return view
end

--VIP: 因为使用了提升速度的方式来获得这种大量数据，所以需要在数据改动时候，调用该方法，很闹心，直接获得了。
function GeneralSkillListPopUpView:refreshSuperMap()
    -- MyPrint("GeneralSkillListPopUpView:refreshSuperMap")
    self.superMap = nil
    self.superMap = self.m_info:getProperty("generalSkillMaps")
end

function GeneralSkillListPopUpView:initView(info, abilityId, skillId)
    if self:init(true) == false then
        Dprint("GeneralSkillListPopUpView init error")
        return false
    end

    -- 技能组新版本开关
    self.m_general_skill_new = CCCommonUtilsForLua:isFunOpenByKey("general_skill_new")
    if self.m_general_skill_new then
        -- 初始化解锁检测条件
        self:initCastleCondition()
        self:initVipCondition()
        self:initSvipCondition()
    end

    --TOOD: VIP C里面也没有对这个info retain，但是后面用到了，这是要做什么？莫非有约定机制？先保持一致。
    self.m_info = info
    if nil == info then
        return false
    end
    self.m_info:retain()
    self.m_abilityId = abilityId
    self.m_skillId = skillId
    self:refreshSuperMap() -- std::map<int,std::map<std::string, std::map<std::string, GeneralSkillInfo*>>>

    self:setIsHDPanel(true)
    self.m_bgNode = cc.Node:create()
    self:addChild(self.m_bgNode)
    CCLoadSprite:call("doResourceByCommonIndex", 100, true)
    CCLoadSprite:call("doResourceByCommonIndex", 4, true)
    CCLoadSprite:call("doResourceByCommonIndex", 7, true)
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_SCIENCE)
    --读取ccbi
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "Generaltianfu_02_Lua.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("GeneralSkillListPopUpView loadccb error")
        return false
    else
        Dprint("GeneralSkillListPopUpView loadccb done")
    end

    self.ccbNode = nodeccb
    self:addChild(nodeccb)
    self:setContentSize(nodeccb:getContentSize())   
    self:call("setSwallowsTouches", true) -- 点击穿透

    if self.m_general_skill_new then -- 新版本
        self.m_viewTitle:setString(getLang("660910")) -- 660910=领主技能
        -- 2019-10-29 新版本隐藏老版本控件
        self.m_skillChangeBtn1:setVisible(false)
        self.m_skillChangeBtn2:setVisible(false)
        self.m_numNode:setVisible(false)

        -- 2019-10-28 新版技能组按钮
        self.m_newSkillGroup:setVisible(true)
        self:initNewSkillChangeBtn()
        -- 服务端还没有，暂时隐藏改名按钮
        self.m_changeNameBtn:setVisible(false)
    else -- 老版本
        if self.m_viewTitle ~= nil then
            self.m_viewTitle:setString(getLang("660910")) -- 660910=领主技能
        end
        -- 对老版本隐藏新控件
        self.m_newSkillGroup:setVisible(false)

        self.m_skillChangeBtn1:setVisible(true)
        self.m_skillChangeBtn2:setVisible(true)
        self.m_numNode:setVisible(true)

        -- 服务端还没有，暂时隐藏改名按钮
        self.m_changeNameBtn:setVisible(false)
    end

    self.selectMapIdx=self.m_info:getProperty("curMapIdx") --GeneralInfo*
    -- Dprint("GeneralSkillListPopUpView:initView() selectMapIdx=", self.selectMapIdx)
    self.skillChangeFlag = false
    self.m_totalH = 0
    local prev = self.m_viewBg:getContentSize().height
    self:changeBGHeight(self.m_viewBg)
    local add = self.m_viewBg:getContentSize().height - prev
    self.m_addH = add
    self.m_container:setContentSize(cc.size(self.m_container:getContentSize().width, self.m_container:getContentSize().height+add))
    self.m_aniContainer:setContentSize(self.m_container:getContentSize())
    self.m_container:setPositionY(self.m_container:getPositionY() - add)
    self.m_aniContainer:setPositionY(self.m_aniContainer:getPositionY() - add)
    self.m_parNode:setPositionY(self.m_parNode:getPositionY() - add/2)
    self.m_changeSkillNode:setPositionY(self.m_changeSkillNode:getPositionY() - add)
    self.m_viewBg:setVisible(false)

    local size2 = self.m_container:getContentSize()

    local node = cc.Node:create()
    self:addChild(node)
    node:setPositionY(-add)

    self.m_guideFlag = false
    self.m_guideNode = cc.Node:create()
    self.m_guideNode:setAnchorPoint(cc.p(0, 0))
    self.m_guideNode:setContentSize(cc.size(160,200))
    if (CCCommonUtils:isIosAndroidPad()) then
        self.m_guideNode:setContentSize(cc.size(384, 480))
    end
    local size = cc.Director:sharedDirector():getIFWinSize()
    self.m_scrollView = cc.ScrollView:create(self.m_container:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:setAnchorPoint(cc.p(0, 0))
    -- self.m_scrollView:call("setTouchPriority", TouchPriority.Touch_Popup)
    self.m_container:addChild(self.m_scrollView)
    if (CCCommonUtils:isIosAndroidPad()) then
        self.m_scrollView:getContainer():setScale(2.0)
        self.m_scrollView:setPositionX(100)
-- --//            self.m_scrollView:setContentSize(self.m_container:getContentSize()*2.f)
    end

    self.m_nameTxt:setString(CCCommonUtils:call("getNameById", self.m_abilityId))
--//        CCCommonUtils:setButtonTitle(self.m_skillChangeBtn1, _lang("137652"))--//137652=方案1
--//        CCCommonUtils:setButtonTitle(self.m_skillChangeBtn2, _lang("137653"))--//137653=方案2
    self.m_txtFlg1:setString("1")
    self.m_txtFlg2:setString("2")

    -- 老版本
    if not self.m_general_skill_new then
        if (self.selectMapIdx==0) then
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn1,_lang("137706"))--//137706=已激活
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn2,_lang("137781"))--//未激活
        elseif (self.selectMapIdx==1) then
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn1,_lang("137781"))--//未激活
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn2,_lang("137706"))--//137706=已激活
        else -- 加入判断，防止新版本切回去出问题
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn1,_lang("137781"))--//未激活
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn2,_lang("137781"))--//未激活
        end
    end

    local showChangeBtnLv = tonumber(CCCommonUtils:call("getPropById", "99006", "k1"))
    local ds_switch = CCCommonUtils:call("getPropById", "99006", "k3")
    -- 老版本
    if not self.m_general_skill_new then
        if (showChangeBtnLv <= GlobalData:call("shared"):getProperty("playerInfo"):getProperty("SVIPLevel") and CCCommonUtils:call("checkVersion", ds_switch)) then
            if self.selectMapIdx == 0 or self.selectMapIdx == 1 then
                self:addBtnParticle(self.selectMapIdx)
            end
        end
    end
    CCCommonUtils:call("setButtonTitle", self.m_changeSkillBtn, _lang("146314"))--//146314=激活

    self.m_tabTxt1:setString(_lang("128000"))
    self.m_tabTxt2:setString(_lang("128001"))
    self.m_tabTxt3:setString(_lang("128002"))
    local fw = self.m_tabTxt3:getContentSize().width
    if (fw>160) then--//防爆框
        self.m_tabTxt3:setScaleX(160.0/fw)
    end

    if(self.m_abilityId=="50000") then
        self:onTabClick1(nil,cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
    elseif(self.m_abilityId=="50001") then
        self:onTabClick2(nil,cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
    else
        self:onTabClick3(nil,cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
    end

    -- self.m_btnResetText:setString(_lang("105447"))
    -- fw = self.m_btnResetText:getContentSize().width
    -- if (fw>220) then --//防爆框
    --     self.m_btnResetText:setScaleX(220.0/fw)
    -- end
    self:resetBtnIcon()

    --兑换天赋开关
    local lord_talent = CCCommonUtilsForLua:isFunOpenByKey("lord_talent")
    self.m_btnExchange:setVisible(lord_talent)

    registerNodeEventHandler(self)
    registerTouchHandler(self)
    return true
end

function GeneralSkillListPopUpView:onEnter()
    -- PopupBaseView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)
    UIComponent:call("getInstance"):call("showPopupView", 1)

    local regObs = registerScriptObserver

    regObs(self, self.generalSkillChange, GENERAL_SKILL_UPDATE)
    regObs(self, self.unLockSkill, GENERAL_UNLOCK_SKILL_UPDATE)
    regObs(self, self.refreshPoint, SAVE_SKILL_SUCCESS)
    regObs(self, self.refreshPoint, SAVE_SKILL_FAIL)
    --//this:getAnimationManager():runAnimationsForSequenceNamed("FadeIn")
end

function GeneralSkillListPopUpView:onExit()
    self:setTouchEnabled(false)
    self:saveData()

    local unregObs = unregisterScriptObserver

    unregObs(self, GENERAL_SKILL_UPDATE)
    unregObs(self, GENERAL_UNLOCK_SKILL_UPDATE)
    unregObs(self, SAVE_SKILL_SUCCESS)
    unregObs(self, SAVE_SKILL_FAIL)
    -- PopupBaseView:onExit()
    if self.m_entry_playCountPoint and self.m_entry_playCountPoint ~= 0 then
        unscheduleScriptFunc(self.m_entry_playCountPoint)
    end
end

function GeneralSkillListPopUpView:refreshPoint(param) --void|ref*
    Dprint("GeneralSkillListPopUpView:refreshPoint param=", param)
    self.m_tabValue1:setString(CC_ITOA(self.m_info:call("getUsePoint", "50000",self.selectMapIdx)))
    self.m_tabValue2:setString(CC_ITOA(self.m_info:call("getUsePoint", "50001",self.selectMapIdx)))
    self.m_tabValue3:setString(CC_ITOA(self.m_info:call("getUsePoint", "50002",self.selectMapIdx)))
    local mapSG = GlobalData:call("shared"):getProperty("generals") --map<string,GeneralInfo>
    local general = table.firstvalue(mapSG) --GeneralInfo
    if general ~= nil then
        self.m_expTxt:setString(_lang_1("105032", CC_ITOA(GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", general, self.selectMapIdx))))
    end
end

function GeneralSkillListPopUpView:resetBtnIcon()
    -- self.m_resetNode:removeAllChildren()

end

function GeneralSkillListPopUpView:getResetItemNum()
    local num = 0
    local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", 200040)
    local cnt = toolInfo:call("getCNT")
    if (cnt > 0) then
        num = num + cnt
    end
    return num
end

function GeneralSkillListPopUpView:saveData()
    if (not self.skillChangeFlag) then
        return
    end

    self.skillChangeFlag = false
    local dict = CCDictionary:create() --CCDictionary
    self:refreshSuperMap()
    local map1 = self.superMap[self.selectMapIdx] -- std::map<std::string, std::map<std::string, GeneralSkillInfo*>>
    local map2 = map1[self.m_abilityId] -- std::map<std::string, GeneralSkillInfo*>
    if map2 == nil then
        return
    end

    for k,v in pairs(map2) do
        local level = v:getProperty("level")
        local source = atoi(CCCommonUtilsForLua:getPropByIdGroup("sk", k, "source"))
        if level ~= 0 and source ~= 3 then -- 排除列王传技能
            dict:setObject(CCInteger:create(level), k)
        end
    end

    local GeneralSkillSaveCommand = Drequire("game.command.GeneralSkillSaveCommand")
    local cmd = GeneralSkillSaveCommand:create(self.m_info:getProperty("uuid"), self.m_abilityId, dict, false, "", self.selectMapIdx)
    cmd:send()
    GeneralManager:call("getInstance"):call("resetGeneralSkillEffectValue")
end

function GeneralSkillListPopUpView:generalSkillChange(obj)
    self.skillChangeFlag = true
    self:refreshView(false)
end

function GeneralSkillListPopUpView:unLockSkill(param)
    self.skillChangeFlag = true
    local skillObj = tolua.cast(param, "CCString")
    local useTime = 0.05
    if (skillObj ~=nil) then
        local tempSkill = skillObj:getCString()
        local tempId = tonumber(tempSkill)

        local skillCell = self.m_scrollView:getContainer():getChildByTag(tempId) --GeneralSkillCell*
        if skillCell then
            local nextVec = skillCell.m_info:getProperty("next") --vector<std:string>
            useTime = 0--//addLineAni(tempId)
            for i = 1, #nextVec, 1 do
                local id = tonumber(nextVec[i])
                local cell = self.m_scrollView:getContainer():getChildByTag(id) --GeneralSkillCell*
                if (cell and cell.m_info:getProperty("level") <= 0) then
                    cell:showUnLockEffect(useTime)
                end
            end
        end
        --//this:schedule(schedule_selector(GeneralSkillListPopUpView:playUnLockEnd), 0.3+useTime)
        unscheduleScriptFunc(self.m_entry_playUnLockEnd)
        self.m_entry_playUnLockEnd = 0
        self.m_entry_playUnLockEnd = scheduleScriptFunc(self, self.playUnLockEnd, 0.7)
    end
end

function GeneralSkillListPopUpView:playUnLockEnd(_time) --void|float
    unscheduleScriptFunc(self.m_entry_playUnLockEnd)
    self.m_entry_playUnLockEnd = 0
    self:refreshView(false)
end

function GeneralSkillListPopUpView:refreshView(moveFlag) --void|bool
--//    CCLoadSprite:doResourceByCommonIndex(105, true)
    if moveFlag == nil then
        moveFlag = true
    end

    self.m_changeSkillBtn:setEnabled(true)
    -- 老版本
    if not self.m_general_skill_new then
        if (self.selectMapIdx==0) then
            self.m_skillChangeBtn1:setEnabled(false)
            self.m_skillChangeBtn2:setEnabled(true)
            self.m_txtFlg2:setColor(cc.c3b(126,106,91))
            self.m_txtFlg1:setColor(cc.c3b(255,206,87))
            CCCommonUtils:call("setSpriteGray",self.m_sprFlg1, false)
            CCCommonUtils:call("setSpriteGray",self.m_sprFlg2, true)

        elseif (self.selectMapIdx==1) then
            self.m_skillChangeBtn1:setEnabled(true)
            self.m_skillChangeBtn2:setEnabled(false)
            self.m_txtFlg1:setColor(cc.c3b(126,106,91))
            self.m_txtFlg2:setColor(cc.c3b(255,206,87))
            CCCommonUtils:call("setSpriteGray", self.m_sprFlg1, true)
            CCCommonUtils:call("setSpriteGray", self.m_sprFlg2, false) 
        else --改一下，否则取消新版本开关可能出问题
            self.m_skillChangeBtn1:setEnabled(true)
            self.m_skillChangeBtn2:setEnabled(true)
            self.m_txtFlg1:setColor(cc.c3b(255,206,87))
            self.m_txtFlg2:setColor(cc.c3b(255,206,87))
            CCCommonUtils:call("setSpriteGray", self.m_sprFlg1, true)
            CCCommonUtils:call("setSpriteGray", self.m_sprFlg2, true) 
        end
    end

    if self.m_general_skill_new then
        -- 2019-10-28 可以改到btn回调里，只执行两次setVisible
        for i = 1, SKILL_TAB_BTN_COUNT do
            self.m_spr_clicked_arr[i]:setVisible(self.selectMapIdx == i-1)
        end
    end

    local showChangeBtnLv = tonumber(CCCommonUtils:call("getPropById", "99006", "k1"))
    local ds_switch = CCCommonUtils:call("getPropById", "99006", "k3")
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

    local mapSG = GlobalData:call("shared"):getProperty("generals") --map<string,GeneralInfo>
    local firstGi = table.firstvalue(mapSG)--GeneralInfo

    if self.m_general_skill_new then -- 新版本
        -- 检测激活按钮显示条件
        local vipCheck = self:checkVipCondition(self.selectMapIdx, false) and self:checkSvipCondition(self.selectMapIdx, false)
        local canUnlock = self:checkCastleCondition(self.selectMapIdx, false) and vipCheck
        if canUnlock and CCCommonUtils:call("checkVersion", ds_switch) then
            if (firstGi:getProperty("curMapIdx")==self.selectMapIdx) then
                self.m_changeSkillNode:setVisible(true)
                self.m_changeSkillBtn:setEnabled(false)
                CCCommonUtils:call("setButtonTitle", self.m_changeSkillBtn, _lang("169629"))--//169629=激活中
            else
                self.m_changeSkillNode:setVisible(true)
                CCCommonUtils:call("setButtonTitle", self.m_changeSkillBtn, _lang("146314"))--//146314=激活
                -- if vipCheck and playerInfo:getProperty("vipEndTime") <= GlobalData:call("shared"):call("getWorldTime") then
                --     self.m_changeSkillBtn:setEnabled(false)
                -- end
            end
        else
            self.m_changeSkillNode:setVisible(false)
        end
    else -- 老版本
        if (showChangeBtnLv<=playerInfo:getProperty("SVIPLevel") and CCCommonUtils:call("checkVersion", ds_switch)) then
            if (firstGi:getProperty("curMapIdx")==self.selectMapIdx) then
                self.m_changeSkillNode:setVisible(false)
            else
                self.m_changeSkillNode:setVisible(true)
                -- if playerInfo:getProperty("vipEndTime") <= GlobalData:call("shared"):call("getWorldTime") then
                --     self.m_changeSkillBtn:setEnabled(false)
                -- end
            end
        else
            self.m_changeSkillNode:setVisible(false)
        end
    end

    self.m_tabValue1:setString(CC_ITOA(self.m_info:call("getUsePoint", "50000",self.selectMapIdx)))
    self.m_tabValue2:setString(CC_ITOA(self.m_info:call("getUsePoint", "50001",self.selectMapIdx)))
    self.m_tabValue3:setString(CC_ITOA(self.m_info:call("getUsePoint", "50002",self.selectMapIdx)))
    self.m_totalH = 0
    self.m_scrollView:getContainer():stopAllActions()
    local scPos = self.m_scrollView:getContentOffset() --Point
    self.m_scrollView:getContainer():removeAllChildren()

    self:refreshSuperMap()
    local it = self.superMap[self.selectMapIdx][self.m_abilityId] --map<std:string, GeneralSkillInfo*>

    if (self.m_info ~= nil and it ~= nil) then
        for k, v in pairs(it) do
            self:addCell(v)
        end
    else
        local skills = CCCommonUtils:call("getPropById", self.m_abilityId, "skill")
        local posStr = CCCommonUtils:call("getPropById", self.m_abilityId, "position")
        local relationStr = CCCommonUtils:call("getPropById", self.m_abilityId, "relation")
        --一堆vector<std:string>
        local posVector = {}
        local relationVector = {}
        local vector1 = {}
        local vector2 = {}
        local vector = {}
        vector = string.split(skills, "|")
        vector1 = string.split(posStr, "|")
        vector2 = string.split(relationStr, "|")

        if (#vector == 0) then
            return
        end

        --lua索引从1开始！
        local i = 1
        local j = 1
        while(i <= #vector) do
            -- posVector = {}
            -- relationVector = {}
            local skillId = vector[i]
            posVector = string.split(vector1[i], ";")

            if (#vector2 >= i and vector2[i] ~= "") then
                relationVector = string.split(vector2[i], ";")
            end

            local info = GeneralSkillInfo:call("create", skillId, 0, "", self.m_abilityId)
            info:setProperty("x", tonumber(posVector[1]))
            info:setProperty("y", tonumber(posVector[0]))

            local tempVec = {}
            j = 1
            while (j <= #relationVector) do
                tempVec[j] = relationVector[j]
                j = j + 1
            end
            info:setProperty("next", tempVec) --本来是循环push_back的。
            self:addCell(info)
            i = i + 1
        end
    end
    self:addLine()
    self:setBtnState()
--//    self.m_totalH -= gapY
    self.m_totalH = -self.m_totalH
    local children = self.m_scrollView:getContainer():getChildren()
    local count = 0
    for i = 1, #children, 1 do
        local node = tolua.cast(children[i], "cc.Node")
        if node ~= nil then
            node:setPositionY(node:getPositionY() + self.m_totalH)
            count = count+1
        end
    end
--//    CCArray *arr = self.m_scrollView:getContainer():getChildren()
--//    int i = 0
--//    while(i < arr:count()){
--//        cc.Node *node = dynamic_cast<cc.Node*>(arr:objectAtIndex(i))
--//        if(node){
--//            node:setPositionY(node:getPositionY() + self.m_totalH)
--//        }
--//        i++
--//    }

    if( firstGi ~= nil ) then
        self.m_expTxt:setString(_lang_1("105032", CC_ITOA(GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", firstGi,self.selectMapIdx))))
    end
    self.m_scrollView:setContentSize(cc.size(640, self.m_totalH))

    local skillOffY = 0
    if (self.m_skillId ~= "") then
        local sid = tonumber(self.m_skillId)
        local skillCell = self.m_scrollView:getContainer():getChildByTag(sid) --GeneralSkillCell*
        if(skillCell) then
            skillOffY = self.m_totalH - skillCell:getPositionY() - self.m_scrollView:getViewSize().height/2
        end
        self.m_skillId = ""
    end
    if (not moveFlag) then
        self.m_scrollView:setContentOffset(scPos)
    else
        local currentY = self.m_container:getContentSize().height - self.m_totalH + 70 + skillOffY
        local maxOffset = self.m_scrollView:maxContainerOffset() --Point
        if(currentY>=maxOffset.y) then
            currentY = maxOffset.y
        end
        if (CCCommonUtils:isIosAndroidPad()) then
            currentY = currentY + 364
            currentY = currentY * 2.4
        end
        self.m_scrollView:setContentOffset(cc.p(0, currentY))
    end
    --//滚动提示
    local tipStr = ""
    if(self.m_abilityId=="50000") then
        tipStr = _lang("3140626")
    elseif(self.m_abilityId=="50001") then
        tipStr = _lang("3140627")
    else
        tipStr = _lang("3140628")
    end
    local label = cc.Label:create() --CCLabel / IF...
    label:setSystemFontSize(20) --setFontSize??
    label:setString(tipStr)
    local arr = CCArray:create()

    -- arr:addObject(CCString:create(tipStr))
    -- local rollText = RollingText:call("createForLua", arr, 400, 186, 155, 123)
    -- self.m_tipsNode:removeAllChildren()
    -- self.m_tipsNode:setPositionX(-200)
    -- self.m_tipsNode:addChild(rollText)

    if (label:getContentSize().width * label:getScaleX() > 400) then --getOriginScaleX
        local arr = CCArray:create()
        arr:addObject(CCString:create(tipStr))
        --TODO: 记得打开
        -- local rollText = RollingText:call("createForLua", arr, 400, 186, 155, 123)
        self.m_tipsNode:removeAllChildren()
        self.m_tipsNode:setPositionX(-200)
        -- self.m_tipsNode:addChild(rollText)
    else
        self.m_tipsNode:setPositionX(0)
        label:setColor(cc.c3b(186,155,123))
        self.m_tipsNode:removeAllChildren()
        self.m_tipsNode:addChild(label)
    end
end

function GeneralSkillListPopUpView:addBtnParticle(type) --void|int
    self.btn_parNode:removeAllChildren()

    local rect = nil
    if not self.m_general_skill_new then
        if (type==0) then
            rect = self.m_skillChangeBtn1:getBoundingBox()
        else
            rect = self.m_skillChangeBtn2:getBoundingBox()
        end
    else
        if self.m_btn_tab_arr[type+1] == nil then
            return
        end
        rect = self.m_btn_tab_arr[type+1]:getBoundingBox()
    end

    local tmpStart = "ShowFire_"
    local maxP = rect.width/2
    local zero = cc.p(0,0)
    for i = 1, 5, 1 do
        local particle = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle:setPosVar(cc.p(rect.width/2, 0))
        particle:setPosition(cc.p(rect.x+rect.width/2, rect.y))
        self.btn_parNode:addChild(particle)

        local particle1 = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle1:setPosVar(cc.p(rect.width/2, 0))
        particle1:setPosition(cc.p(rect.x+rect.width/2, rect.y+rect.height-8))
        self.btn_parNode:addChild(particle1)
    end

    tmpStart = "ShowFireUp_"
    maxP = rect.height/4
    for i = 1, 5, 1 do
        local particle = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle:setPosVar(cc.p(0, rect.height/2))
        particle:setPosition(cc.p(rect.x, rect.y+rect.height/2))
        self.btn_parNode:addChild(particle)

        local particle1 = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle1:setPosVar(cc.p(0, rect.height/2))
        particle1:setPosition(cc.p(rect.x+rect.width, rect.y+rect.height/2))
        self.btn_parNode:addChild(particle1)
    end
end

-- 激活
function GeneralSkillListPopUpView:onChangeSkillBtnClick(pSender, pCCControlEvent)
    Dprint("GeneralSkillListPopUpView:onChangeSkillBtnClick")
    if GeneralManager:call("getInstance"):call("checkSkillActivating", "603100")==true then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("167018"))
        return
    end

    local skillType=""
    local idx=0
    if self.m_general_skill_new then -- 新版本
        idx = self.selectMapIdx -- 选中项id
    end
    local mapSG = GlobalData:call("shared"):getProperty("generals") --map<string,GeneralInfo>
    local info = table.firstvalue(mapSG)--GeneralInfo
    local curMapIdx = info:getProperty("curMapIdx")
    if not self.m_general_skill_new then -- 老版本
        if (curMapIdx==0) then
            idx=1
        elseif (curMapIdx==1) then
            idx=0
        else
            idx=self.selectMapIdx
        end
    end
    local changeToNo=true

    self:refreshSuperMap()
    local tempSuperMap = info:getProperty("generalSkillMaps")
    local firstV = tempSuperMap[idx]
    if firstV ~= nil then
        for k, v in pairs(firstV) do
            for p, q in pairs(v) do
                if q and q:getProperty("level") > 0 then
                    changeToNo = false
                    break
                end
            end
            if changeToNo == false then
                break
            end
        end
    end

    if (changeToNo) then
        YesNoDialog:call("showYesDialog",_lang("137655"))
    else
        local function cf()
            self:StartChangeSkill()
        end
        if self.m_general_skill_new then
	        YesNoDialog:call("show", _lang_1("660913", CC_ITOA(idx+1)) , cc.CallFunc:create(cf)) -- 660913=是否切换至技能组{0}
        else
            local changeCost = tonumber(CCCommonUtils:call("getPropById", "99006", "k2"))
            YesNoDialog:call("show", _lang_1("137656", CC_ITOA(changeCost)) , cc.CallFunc:create(cf))
        end
    end
end

--#pragma mark 切换技能
function GeneralSkillListPopUpView:StartChangeSkill()
    local idx=0
    if self.m_general_skill_new then -- 新版本
        idx = self.selectMapIdx -- 选中项id
    end
    local mapSG = GlobalData:call("shared"):getProperty("generals") --map<string,GeneralInfo>
    local info = table.firstvalue(mapSG)--GeneralInfo
    local curMapIdx = info:getProperty("curMapIdx")
    if not self.m_general_skill_new then
        if (curMapIdx==0) then
            idx=1
        elseif (curMapIdx==1) then
            idx=0
        else
            idx=self.selectMapIdx
        end
    end

    local GeneralSkillSwitchCommand = Drequire("game.command.GeneralSkillSwitchCommand")
    local function callback(param)
        self:ChangeSkillCallBack(param)
    end
    local  cmd = GeneralSkillSwitchCommand:create(info:getProperty("uuid"), idx, callback, callback)
    cmd:send()
    self.m_changeSkillBtn:setEnabled(false)
    --AdjustII:SwitchSkillPage
    local param = {which = idx + 1}
    sendAdjustStatistic("SwitchSkillPage", param)
end

function GeneralSkillListPopUpView:ChangeSkillCallBack(dictTable)
    local gold = nil
    if dictTable ~= nil then
        gold = dictTable["gold"]
    end

    if (gold ~= nil) then
        local tmpInt = tonumber(gold)
        UIComponent:call("getInstance"):call("updateGold", tmpInt)

        local mapSG = GlobalData:call("shared"):getProperty("generals") --map<string,GeneralInfo>
        local info = table.firstvalue(mapSG)--GeneralInfo
        local curMapIdx = info:getProperty("curMapIdx")

        --if self.m_general_skill_new then -- 新版本
        -- 切换后的页面在 dictTable["infoDic"]["page"]
        local infoDic = dictTable["infoDic"]
        if infoDic ~= nil and infoDic["page"] ~= nil then
            local page = tonumber(infoDic["page"])
            if page ~= nil then
                info:setProperty("curMapIdx", page-1)
                if self.m_general_skill_new then -- 新版本
                    self.m_spr_clicked_arr[self.selectMapIdx+1]:setVisible(false)
                    self.selectMapIdx = page-1
                    self.m_spr_clicked_arr[self.selectMapIdx+1]:setVisible(true)
                else
                    self.selectMapIdx = page-1
                end
            end
        end
        -- else -- 老版本
        --     if (curMapIdx==0) then
        --         info:setProperty("curMapIdx", 1)
        --         self.selectMapIdx = 1
        --     elseif (curMapIdx==1) then
        --         info:setProperty("curMapIdx", 0)
        --         self.selectMapIdx = 0
        --     end	
        -- end
    end

    GeneralManager:call("getInstance"):call("resetGeneralSkillEffectValue")
    GeneralManager:call("getInstance"):call("resetSkillCDMap")
    self.m_changeSkillBtn:setEnabled(true)

    if not self.m_general_skill_new then -- 老版本
        if(self.selectMapIdx==0) then
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn1,_lang("137706"))--//137706=已激活
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn2,_lang("137781"))--//未激活
        elseif (self.selectMapIdx==1) then
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn1,_lang("137781"))--//未激活
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn2,_lang("137706"))--//137706=已激活
        else -- 加入判断，防止新版本切回去出问题
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn1,_lang("137781"))--//未激活
            CCCommonUtils:call("setButtonTitle", self.m_skillChangeBtn2,_lang("137781"))--//未激活
        end
        if self.selectMapIdx == 0 or self.selectMapIdx == 1 then
            self:addBtnParticle(self.selectMapIdx)
        end
    end
    self:playChangeSkillAni(self.selectMapIdx)
    if self.m_general_skill_new then -- 新版本
        self.m_changeSkillNode:setVisible(true)
        self.m_changeSkillBtn:setEnabled(false)
        CCCommonUtils:call("setButtonTitle", self.m_changeSkillBtn, _lang("169629"))--//169629=激活中
    else -- 老版本
        self.m_changeSkillNode:setVisible(false)
    end
end

function GeneralSkillListPopUpView:onTabClick1(pSender, pCCControlEvent)
    self:saveData()
    --//CCLoadSprite:doResourceByCommonIndex(105, true)
    self.m_bgNode:removeAllChildren()
    local tbg = CCLoadSprite:call("loadResource", "UI_UseSkill_picture_blackwhite.png")
    local tBatchNode = cc.SpriteBatchNode:createWithTexture(tbg:getTexture())
    local maxHight = cc.Director:sharedDirector():getIFWinSize().height
    local curHight = -500
    while (curHight < maxHight) do
        --//        auto bg = CCLoadSprite:createSprite("UI_UseSkill_picture_01.png")
        local bg = CCCommonUtils:call("addFilterSprite", "UI_UseSkill_picture_blackwhite.png", CCCommonUtils:call("covertHSBToRGB", 20, 0.77, 1.0), 0, 1.04, 4.4)
        bg:setAnchorPoint(cc.p(0, 1))

        if (CCCommonUtils:isIosAndroidPad()) then
            bg:setScale(2.4)
        end

        bg:setPosition(cc.p(0, curHight))
        curHight = curHight + bg:getContentSize().height
        tBatchNode:addChild(bg)
    end
    self.m_bgNode:addChild(tBatchNode)
    self.m_abilityId = "50000"
    self.m_tab1:setEnabled(false)
    self.m_tab2:setEnabled(true)
    self.m_tab3:setEnabled(true)

    self.m_tabTxt1:setColor(cc.c3b(225,52,52))
    self.m_tabValue1:setColor(cc.c3b(225,52,52))

    self.m_tabTxt2:setColor(cc.c3b(47,91,96))
    self.m_tabValue2:setColor(cc.c3b(47,91,96))

    self.m_tabTxt3:setColor(cc.c3b(74,106,25))
    self.m_tabValue3:setColor(cc.c3b(74,106,25))

    local viewH = self.m_viewBg:getContentSize().height
    self.m_viewBg:initWithSpriteFrame(CCLoadSprite:call("loadResource", "UI_Skill_Red.png"))

    if (CCCommonUtils:isIosAndroidPad()) then
        self.m_viewBg:setPreferredSize(cc.size(1536,viewH))
    else
        self.m_viewBg:setContentSize(cc.size(640,viewH))
    end

    self.m_viewBg:setAnchorPoint(cc.p(0.5, 1.0))
    self.m_parNode:removeAllChildren()
    for i=1, 2, 1 do
        local particle = ParticleController:call("createParticle", "SkillBG_R_" .. i )
        particle:setPositionY(i==1 and -self.m_addH or self.m_addH)
        self.m_parNode:addChild(particle)
    end
    self:refreshView()
end

function GeneralSkillListPopUpView:onTabClick2(pSender, pCCControlEvent)
    self:saveData()
    --// CCLoadSprite:doResourceByCommonIndex(105, true)
    self.m_bgNode:removeAllChildren()
    local tbg = CCLoadSprite:call("loadResource", "UI_UseSkill_picture_blackwhite.png")
    local tBatchNode = cc.SpriteBatchNode:createWithTexture(tbg:getTexture())
    local maxHight = cc.Director:sharedDirector():getIFWinSize().height
    local curHight = -500
    while (curHight<maxHight) do
        --//        auto bg = CCLoadSprite:createSprite("UI_UseSkill_picture_02.png")
        local bg = CCCommonUtils:call("addFilterSprite", "UI_UseSkill_picture_blackwhite.png", CCCommonUtils:call("covertHSBToRGB", 190, 0.77, 1.0), 0, 1.04, 4.4)
        bg:setAnchorPoint(cc.p(0, 1))
        bg:setPosition(cc.p(0, curHight))
        curHight = curHight + bg:getContentSize().height
        tBatchNode:addChild(bg)
    end

    if (CCCommonUtils:isIosAndroidPad()) then
        tBatchNode:setScale(2.4)
    end

    self.m_bgNode:addChild(tBatchNode)
    self.m_abilityId = "50001"
    self.m_tab1:setEnabled(true)
    self.m_tab2:setEnabled(false)
    self.m_tab3:setEnabled(true)

    self.m_tabTxt1:setColor(cc.c3b(102,52,50))
    self.m_tabValue1:setColor(cc.c3b(102,52,50))

    self.m_tabTxt2:setColor(cc.c3b(0,182,227))
    self.m_tabValue2:setColor(cc.c3b(0,182,227))

    self.m_tabTxt3:setColor(cc.c3b(74,106,25))
    self.m_tabValue3:setColor(cc.c3b(74,106,25))

    local viewH = self.m_viewBg:getContentSize().height
    self.m_viewBg:initWithSpriteFrame(CCLoadSprite:loadResource("skill_bg_blue.png"))
    self.m_viewBg:setContentSize(cc.size(640,viewH))
    self.m_viewBg:setAnchorPoint(cc.p(0.5, 1.0))
    self.m_parNode:removeAllChildren()
    for i=1, 2, 1 do
        local particle = ParticleController:call("createParticle", "SkillBG_B_" .. i)
        particle:setPositionY(i==1 and -self.m_addH or self.m_addH)
        self.m_parNode:addChild(particle)
    end
    self:refreshView()
end

function GeneralSkillListPopUpView:onTabClick3(pSender, pCCControlEvent)
    self:saveData()
    --// CCLoadSprite:doResourceByCommonIndex(105, true)
    self.m_bgNode:removeAllChildren()
    local tbg = CCLoadSprite:loadResource("UI_UseSkill_picture_blackwhite.png")
    local tBatchNode = cc.SpriteBatchNode:createWithTexture(tbg:getTexture())
    local maxHight = cc.Director:sharedDirector():getIFWinSize().height
    local curHight = -500
    while (curHight<maxHight) do
        --//        auto bg = CCLoadSprite:createSprite("UI_UseSkill_picture_03.png")
        local bg = CCCommonUtils:call("addFilterSprite", "UI_UseSkill_picture_blackwhite.png", CCCommonUtils:call("covertHSBToRGB", 108, 0.77, 1.0), 0, 1.04, 4.4)
        bg:setAnchorPoint(cc.p(0, 1))
        bg:setPosition(cc.p(0, curHight))
        curHight = curHight + bg:getContentSize().height
        tBatchNode:addChild(bg)
    end

    if (CCCommonUtils:isIosAndroidPad()) then
        tBatchNode:setScale(2.4)
    end

    self.m_bgNode:addChild(tBatchNode)
    self.m_abilityId = "50002"
    self.m_tab1:setEnabled(true)
    self.m_tab2:setEnabled(true)
    self.m_tab3:setEnabled(false)

    self.m_tabTxt1:setColor(cc.c3b(102,52,50))
    self.m_tabValue1:setColor(cc.c3b(102,52,50))

    self.m_tabTxt2:setColor(cc.c3b(47,91,96))
    self.m_tabValue2:setColor(cc.c3b(47,91,96))

    self.m_tabTxt3:setColor(cc.c3b(157,227,0))
    self.m_tabValue3:setColor(cc.c3b(157,227,0))

    local viewH = self.m_viewBg:getContentSize().height
    self.m_viewBg:initWithSpriteFrame(CCLoadSprite:loadResource("skill_bg_green.png"))
    self.m_viewBg:setContentSize(cc.size(640,viewH))
    self.m_viewBg:setAnchorPoint(cc.p(0.5, 1.0))
    self.m_parNode:removeAllChildren()
    for i=1,2,1 do
        local particle = ParticleController:call("createParticle", "SkillBG_G_".. i)
        particle:setPositionY(i==1 and -self.m_addH or self.m_addH)
        self.m_parNode:addChild(particle)
    end
    self:refreshView()
end

function GeneralSkillListPopUpView:onSkillChangeBtn1Click(pSender, pCCControlEvent)
    -- CCLOGFUNC()

    if(self.selectMapIdx==0) then
        return
    end
    self.selectMapIdx=0
    self:refreshView()
end

function GeneralSkillListPopUpView:onSkillChangeBtn2Click(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    local ds_switch = CCCommonUtils:getPropById("99006", "k3")
    if(CCCommonUtils:call("checkVersion", ds_switch)==false) then
        YesNoDialog:call("show", _lang("138145"), nil)--//138145=功能即将开放，敬请期待！
        return
    end
    
    local showLv = CCCommonUtils:getPropById("99006", "k1")
    if (tonumber(showLv) > GlobalData:call("shared"):getProperty("playerInfo"):getProperty("SVIPLevel")) then
        YesNoDialog:call("show", _lang_1("137657",showLv), nil)--//137657=尊敬的领主大人，您需要达到SVIP{0}才能使用该功能。
        return
    end

    if(self.selectMapIdx==1) then
        return
    end

    self.selectMapIdx=1
    self:refreshView()
end


-- 2019-10-28 统一处理技能组页签切换 btn_index 范围与self.selectMapIdx一致（0-4），分别对应技能组1-5
function GeneralSkillListPopUpView:onSkillChangeImpl(btn_index)
    -- 检测城堡、vip、svip条件
    if self:checkCastleCondition(btn_index, true) and self:checkVipCondition(btn_index, true) and self:checkSvipCondition(btn_index, true) then
        if self.selectMapIdx == btn_index then
            return
        end

        self.selectMapIdx = btn_index
        self:refreshView()
    end
end

function GeneralSkillListPopUpView:onSkillGroupChange1(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    -- 检测城堡、vip、svip条件
    self:onSkillChangeImpl(0)
end

function GeneralSkillListPopUpView:onSkillGroupChange2(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    local ds_switch = CCCommonUtils:getPropById("99006", "k3")
    if(CCCommonUtils:call("checkVersion", ds_switch)==false) then
        YesNoDialog:call("show", _lang("138145"), nil)--//138145=功能即将开放，敬请期待！
        return
    end

    -- 检测城堡、vip、svip条件
    self:onSkillChangeImpl(1)
end

-- 2019-10-28 hyp 新增技能组按钮
function GeneralSkillListPopUpView:onSkillGroupChange3(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    local ds_switch = CCCommonUtils:getPropById("99006", "k3")
    if(CCCommonUtils:call("checkVersion", ds_switch)==false) then
        YesNoDialog:call("show", _lang("138145"), nil)--//138145=功能即将开放，敬请期待！
        return
    end

    -- 检测城堡、vip、svip条件
    self:onSkillChangeImpl(2)
end

function GeneralSkillListPopUpView:onSkillGroupChange4(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    local ds_switch = CCCommonUtils:getPropById("99006", "k3")
    if(CCCommonUtils:call("checkVersion", ds_switch)==false) then
        YesNoDialog:call("show", _lang("138145"), nil)--//138145=功能即将开放，敬请期待！
        return
    end

    -- 检测城堡、vip、svip条件
    self:onSkillChangeImpl(3)
end

function GeneralSkillListPopUpView:onSkillGroupChange5(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    local ds_switch = CCCommonUtils:getPropById("99006", "k3")
    if(CCCommonUtils:call("checkVersion", ds_switch)==false) then
        YesNoDialog:call("show", _lang("138145"), nil)--//138145=功能即将开放，敬请期待！
        return
    end

    -- 检测城堡、vip、svip条件
    self:onSkillChangeImpl(4)
end

function GeneralSkillListPopUpView:onSkillReset(pSender, pCCControlEvent)
    if GeneralManager:call("getInstance"):call("checkSkillActivating", "603100")==true then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("167019"))
        return
    end
    self:refreshSuperMap()
    local skillIt = self.superMap[self.selectMapIdx][self.m_abilityId]
    if (skillIt == nil) then--//study skill
        local index = -1
        local i = 0
        local abilityToChoose = self.m_info:getProperty("abilityToChoose") --vec<str>
        while (i < #abilityToChoose) do
            if (self.m_abilityId == abilityToChoose[i + 1]) then
                index = i
                break
            end
            i = i + 1
        end
        if(index == -1)then
            return
        end
        local GeneralAbilityChooseCommand = Drequire("game.command.GeneralAbilityChooseCommand")
        local cmd = GeneralAbilityChooseCommand:create(self.m_info:getProperty("uuid"), index, self.m_abilityId)
        cmd:sendAndRelease()
        GeneralManager:call("getInstance"):call("addGeneralAbility", self.m_info, self.m_abilityId)
        self.m_info:setProperty("abilityToChoose", {})
        PopupViewController:call("goBackPopupView")
    else--//resest skill point
        local function callback()
            self:confirmResetSkill()
        end
        if(self:getResetItemNum()>0) then
            YesNoDialog:call("show", _lang("105453") , cc.CallFunc:create(callback))
        else
            local cost = GlobalData:call("shared"):getProperty("generalConfig"):getProperty("abilityResetGold")
            local dialog = YesNoDialog:call("show", _lang("105453") , cc.CallFunc:create(callback), cost)
            dialog:call("setYesText", _lang("105447"))
        end
    end
end

function GeneralSkillListPopUpView:confirmResetSkill()
    local cost = GlobalData:call("shared"):getProperty("generalConfig"):getProperty("abilityResetGold")
    local itemUUid = ""
    if (self:getResetItemNum()>0) then
        local toolInfo = ToolController:call("getInstance"):call("getToolInfoByIdForLua", 200040)
        itemUUid = toolInfo:getProperty("uuid")
    end
    if (not CCCommonUtils:call("isEnoughResourceByType", WorldResourceType.Gold, cost) and itemUUid=="") then
        YesNoDialog:call("gotoPayTips")
        return
    end
    self.m_lastPoint = GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", self.m_info,self.selectMapIdx)
    self.m_skillResetBtn:setEnabled(false)

    GeneralSkillResetCommand = Drequire("game.command.GeneralSkillResetCommand")
    local function callback(param)
        self:resetSuccess(param)
    end
    local uuid = self.m_info:getProperty("uuid")
    local cmd = GeneralSkillResetCommand:create(uuid, self.m_abilityId, itemUUid, self.selectMapIdx, callback)
    cmd:sendAndRelease()

    --AdjustII:ClearSkillPoint
    local param = {uuid = uuid, abilityId = self.m_abilityId, itemUuid = itemUUid, which = tonumber(self.selectMapIdx) + 1}
    sendAdjustStatistic("ClearSkillPoint", param)

end

function GeneralSkillListPopUpView:resetSuccess(param) -- void| ccdict or dictTable?
    GeneralManager:call("getInstance"):call("resetGeneralSkillEffectValue")
    --//GeneralManager:getInstance():resetSaveSkillStat(0, "602700")
    GeneralManager:call("getInstance"):call("resetSkillCDMap")
    CCSafeNotificationCenter:postNotification("Skill_Reset_Effect")
    self:playResetAni(self.m_info:call("getUsePoint", "50000",self.selectMapIdx), self.m_info:call("getUsePoint", "50001",self.selectMapIdx),self.m_info:call("getUsePoint", "50002",self.selectMapIdx))

    self.m_info:call("resetGsmLevel", self.selectMapIdx, "50000")
    self.m_info:call("resetGsmLevel", self.selectMapIdx, "50001")
    self.m_info:call("resetGsmLevel", self.selectMapIdx, "50002")
    --schedule once
    local function localFunc()
        self:delayPlayAni()
    end
    performWithDelay(self, localFunc, 0.9)
    self:resetBtnIcon()
end

function GeneralSkillListPopUpView:playResetAni(v1, v2, v3) --void|int,int,int
    local pos = self.m_aniContainer:convertToNodeSpace(cc.p(320, self.m_aniContainer:getContentSize().height+150))
    local worldPos = self.m_tabValue1:getParent():convertToWorldSpace(cc.p(self.m_tabValue1:getPosition()))
    local startPoint = self.m_aniContainer:convertToNodeSpace(worldPos)
    local m_flyX = startPoint.x
    local m_flyY = startPoint.y

    local toX = pos.x
    local toY = pos.y
    local num = math.min(35, v1)
    local delayTime = 1.2
    local randFunc = function(m, n)
        math.randomseed(tostring(os.time()):reverse():sub(1, 6))
        return math.random(m, n)
    end
    for i = 0, num - 1, 1 do
        local pNode = cc.Node:create()
        local endPoint = cc.p(toX, toY)
        local angle = cc.pGetAngle(startPoint, endPoint)
        local angle2 = math.abs(angle)
        pNode:setPosition(startPoint)
        local ball = CCLoadSprite:createSprite("skill_fly_ball.png")
        ball:setOpacity(0)
        pNode:addChild(ball,1000)
        local sc1 = cc.Sequence:create(cc.DelayTime:create(0.2),cc.FadeIn:create(0.1),cc.ScaleTo:create(0.5, 0.3))
        local sc2 = cc.Sequence:create(cc.DelayTime:create(0.2),cc.FadeIn:create(0.1),cc.FadeOut:create(0.5))
        local swp = cc.Spawn:create(sc1,sc2)
        ball:runAction(swp)

        local beziercofig = {} --ccBezierConfig
        local rand = randFunc(1,100)
        if (rand%2==0) then
            beziercofig[1] = cc.p(m_flyX+randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX+randFunc(30,60),toY)
        else
            beziercofig[1] = cc.p(m_flyX-randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX-randFunc(30,60),toY)
        end
        if (angle2<15) then
            angle = 0
        else
            angle = 90-angle
        end

        local useFactor = (toY - m_flyY) / 400.0
        useFactor = math.max(useFactor, 1)
        local useTime = delayTime + i * 0.08
        if (num > 30) then
            useTime = delayTime + i * 0.07
        end
        beziercofig[3] = endPoint
        local forward = cc.BezierTo:create(useTime, beziercofig)
        forward = tolua.cast(forward, "cc.ActionInterval")
    
        local s1 = cc.Sequence:create(forward ,cc.DelayTime:create(0.05))
        local s2 = cc.Sequence:create(cc.RotateTo:create(useTime*0.7, angle))
        local sp = cc.Spawn:create(s1,s2)
        pNode:runAction(sp)
        self.m_aniContainer:addChild(pNode, 10000)
    end

    pos = self.m_aniContainer:convertToNodeSpace(cc.p(320, self.m_aniContainer:getContentSize().height+150))
    worldPos = self.m_tabValue2:getParent():convertToWorldSpace(cc.p(self.m_tabValue1:getPosition()))
    startPoint = self.m_aniContainer:convertToNodeSpace(worldPos)
    m_flyX = startPoint.x
    m_flyY = startPoint.y

    toX = pos.x
    toY = pos.y
    num = math.min(35, v2)
    for i = 0, num - 1, 1 do
        local pNode = cc.Node:create()
        local endPoint = cc.p(toX, toY)
        local angle= cc.pGetAngle(startPoint, endPoint)
        local angle2 = math.abs(angle)
        pNode:setPosition(startPoint)
        local ball = CCLoadSprite:createSprite("skill_fly_ball.png")
        ball:setOpacity(0)
        pNode:addChild(ball,1000)
        sc1 = cc.Sequence:create(cc.DelayTime:create(0.2),cc.FadeIn:create(0.1),cc.ScaleTo:create(0.5, 0.3))
        sc2 = cc.Sequence:create(cc.DelayTime:create(0.2),cc.FadeIn:create(0.1),cc.FadeOut:create(0.5))
        swp = cc.Spawn:create(sc1,sc2)
        ball:runAction(swp)

        local beziercofig = {} --ccBezierConfig
        local rand = randFunc(1,100)
        if (rand%2==0) then
            beziercofig[1] = cc.p(m_flyX+randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX+randFunc(30,60),toY)
        else
            beziercofig[1] = cc.p(m_flyX-randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX-randFunc(30,60),toY)
        end
        if(angle2<15) then
            angle = 0
        else
            angle = 90-angle
        end
        local useFactor = (toY - m_flyY)/400.0
        useFactor = math.max(useFactor, 1)
        local useTime = delayTime + i*0.08
        if (num>30) then
            useTime = delayTime + i*0.07
        end
        beziercofig[3] = endPoint
        local forward = cc.BezierTo:create(useTime, beziercofig)
        forward = tolua.cast(forward, "cc.ActionInterval")
        local s1 = cc.Sequence:create(forward ,cc.DelayTime:create(0.05))
        local s2 = cc.Sequence:create(cc.RotateTo:create(useTime*0.7, angle))
        local sp = cc.Spawn:create(s1,s2)
        pNode:runAction(sp)
        self.m_aniContainer:addChild(pNode, 10000)
    end

    pos = self.m_aniContainer:convertToNodeSpace(cc.p(320, self.m_aniContainer:getContentSize().height+150))
    worldPos = self.m_tabValue3:getParent():convertToWorldSpace(cc.p(self.m_tabValue1:getPosition()))
    startPoint = self.m_aniContainer:convertToNodeSpace(worldPos)
    m_flyX = startPoint.x
    m_flyY = startPoint.y

    toX = pos.x
    toY = pos.y
    num = math.min(35,v3)
    for i=0, num - 1, 1 do
        local pNode = cc.Node:create()
        local endPoint = cc.p(toX, toY)
        local angle= cc.pGetAngle(startPoint, endPoint)
        local angle2 = math.abs(angle)
        pNode:setPosition(startPoint)
        local ball = CCLoadSprite:createSprite("skill_fly_ball.png")
        ball:setOpacity(0)
        pNode:addChild(ball,1000)
        local sc1 = cc.Sequence:create(cc.DelayTime:create(0.2),cc.FadeIn:create(0.1),cc.ScaleTo:create(0.5, 0.3))
        local sc2 = cc.Sequence:create(cc.DelayTime:create(0.2),cc.FadeIn:create(0.1),cc.FadeOut:create(0.5))
        local swp = cc.Spawn:create(sc1,sc2)
        ball:runAction(swp)

        local  beziercofig = {} --ccBezierConfig
        local rand = randFunc(1,100)
        if (rand%2==0) then
            beziercofig[1] = cc.p(m_flyX+randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX+randFunc(30,60),toY)
        else
            beziercofig[1] = cc.p(m_flyX-randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX-randFunc(30,60),toY)
        end
        if (angle2<15) then
            angle = 0
        else
            angle = 90-angle
        end
        local useFactor = (toY - m_flyY)/400.0
        useFactor = math.max(useFactor, 1)
        local useTime = delayTime + i*0.08
        if(num>30) then
            useTime = delayTime + i*0.07
        end
        beziercofig[3] = endPoint
        local forward = cc.BezierTo:create(useTime, beziercofig)
        forward = tolua.cast(forward, "cc.ActionInterval")
        local s1 = cc.Sequence:create(forward ,cc.DelayTime:create(0.05))
        local s2 = cc.Sequence:create(cc.RotateTo:create(useTime*0.7, angle))
        local sp = cc.Spawn:create(s1,s2)
        pNode:runAction(sp)
        self.m_aniContainer:addChild(pNode, 10000)
    end
end

function GeneralSkillListPopUpView:playChangeSkillAni(type) --void|int
    local pos = self.m_aniContainer:convertToNodeSpace(cc.p(320, self.m_aniContainer:getContentSize().height+150))
    local worldPos = self.m_changeSkillBtn:getParent():convertToWorldSpace(cc.p(self.m_changeSkillBtn:getPosition()))
    local startPoint = self.m_aniContainer:convertToNodeSpace(worldPos)
    local m_flyX = startPoint.x
    local m_flyY = startPoint.y

    local toX = 0
    local toY = 0
    if (type==0) then
        local worldPos = self.m_skillChangeBtn1:getParent():convertToWorldSpace(cc.p(self.m_skillChangeBtn1:getPosition()))
        local startPoint = self.m_aniContainer:convertToNodeSpace(worldPos)
        toY = startPoint.y-(self.m_skillChangeBtn1:getContentSize().height)
        if (CCCommonUtils:isIosAndroidPad()) then
            toX = (self.m_skillChangeBtn1:getContentSize().width/2*2.4)
        else
            toX = startPoint.x+(self.m_skillChangeBtn1:getContentSize().width/2)
        end
    else
        local worldPos = self.m_skillChangeBtn2:getParent():convertToWorldSpace(cc.p(self.m_skillChangeBtn2:getPosition()))
        local startPoint = self.m_aniContainer:convertToNodeSpace(worldPos)
        toY = startPoint.y-(self.m_skillChangeBtn2:getContentSize().height)
        if (CCCommonUtils:isIosAndroidPad()) then
            toX = startPoint.x+(self.m_skillChangeBtn1:getContentSize().width/2*2.4)
        else
            toX = startPoint.x+(self.m_skillChangeBtn1:getContentSize().width/2)
        end
    end

    local randFunc = function(m, n)
        math.randomseed(tostring(os.time()):reverse():sub(1, 6))
        return math.random(m, n)
    end

    local num = 40
    local delayTime = 1.2
    for i = 0, num - 1, 1 do 
        local pNode = cc.Node:create()
        local endPoint = cc.p(toX, toY)
        local angle= cc.pGetAngle(startPoint, endPoint)
        local angle2 = math.abs(angle)
        pNode:setPosition(startPoint)
        local ball = CCLoadSprite:createSprite("skill_fly_ball.png")
        ball:setOpacity(0)
        pNode:addChild(ball,1000)
        local sc1 = cc.Sequence:create(cc.DelayTime:create(0.2),cc.FadeIn:create(0.1),cc.ScaleTo:create(1.5, 0.3))
        local sc2 = cc.Sequence:create(cc.DelayTime:create(0.2),cc.FadeIn:create(0.1),cc.FadeOut:create(1.5))
        local swp = cc.Spawn:create(sc1,sc2)
        ball:runAction(swp)

        local beziercofig = {}--ccBezierConfig
        local rand = randFunc(1,100)
        if (rand%2==0) then
            beziercofig[1] = cc.p(m_flyX+randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX+randFunc(30,60),toY)
        else
            beziercofig[1] = cc.p(m_flyX-randFunc(30,60),m_flyY)
            beziercofig[2] = cc.p(toX-randFunc(30,60),toY)
        end
        if(angle2<15) then
            angle = 0
        else
            angle = 90-angle
        end
        local useFactor = (toY - m_flyY)/400.0
        useFactor = math.max(useFactor, 1)
        local useTime = delayTime + i*0.08
        beziercofig[3] = endPoint
        local forward = cc.BezierTo:create(useTime, beziercofig)
        forward = tolua.cast(forward, "cc.ActionInterval")
        local s1 = cc.Sequence:create(forward ,cc.DelayTime:create(0.05))
        local s2 = cc.Sequence:create(cc.RotateTo:create(useTime*0.7, angle))--//
        local sp = cc.Spawn:create(s1,s2)
        pNode:runAction(sp)
        self.m_aniContainer:addChild(pNode, 10000)
    end

end

function GeneralSkillListPopUpView:onAbilityResetClick(pSender, pCCControlEvent)
    local cost = GlobalData:call("shared"):getProperty("generalConfig"):getProperty("abilityResetGold")
    local function localFunc()
        self:confirmResetAbility()
    end
    local dialog = YesNoDialog:call("show", _lang_1("105454", CC_ITOA(cost)), cc.CallFunc:create(localFunc), cost)
    dialog:call("setYesText",_lang("105448"))
end

function GeneralSkillListPopUpView:confirmResetAbility()
    local cost = GlobalData:call("shared"):getProperty("generalConfig"):getProperty("abilityResetGold")
    if (not CCCommonUtils:call("isEnoughResourceByType", WorldResourceType.Gold, cost)) then
--//        CCCommonUtils:flyText(_lang("104912"))
        YesNoDialog:call("gotoPayTips")
        return
    end
    local index = 0
    local ability = self.m_info:getProperty("ability") --vec<str>
    while (index < #ability) do
        if(ability[index + 1] == self.m_abilityId) then
            GeneralAbilityResetCommand = Drequire("game.command.GeneralAbilityResetCommand")
            local cmd = GeneralAbilityResetCommand:create(self.m_info:getProperty("uuid"), self.m_abilityId, index, self.m_abilityId)
            cmd:sendAndRelease()
            break
        end
        index = index + 1
    end
    GeneralManager:call("getInstance"):call("removeGeneralAbility", self.m_info, self.m_abilityId, self.selectMapIdx)
    --这里在Lua里有待商榷
    -- AutoSafeRef tempr(this)
    PopupViewController:call("goBackPopupView")
    self:closeSelf()
end

function GeneralSkillListPopUpView:addCell(info) --void|GeneralSkillInfo *
    local skillId = info:getProperty("skillId")
    if CCCommonUtilsForLua:call("getPropByIdGroup", "sk", skillId, "source") == "3" then
        -- 来源为3的是列王传技能，不在天赋界面显示
        return 
    end

    local GeneralSkillCell = Drequire("game.general.GeneralSkillCell")
    local cell = GeneralSkillCell:create(info, self.m_info,self.m_aniContainer,false,self.selectMapIdx)
    --TODO: 这里可能需要tolua.cast再使用方法？
    cell:setTag(tonumber(skillId))
    cell:setPosition(self:getPointByIndex(info:getProperty("x"), info:getProperty("y")))
--//    if (CCCommonUtils:isIosAndroidPad())
--//    {
--//        cell:setScale(2.0f)
--//        cell:setPosition(getPointByIndex(info:x*2, info:y*2))
--//    }
    self.m_scrollView:addChild(cell, 2)
    if (self.m_totalH > cell:getPositionY()) then
        self.m_totalH = cell:getPositionY()
    end
    if (self.m_guideFlag == false) then
        self.m_guideFlag = true
        cell:addChild(self.m_guideNode)
    end
end

function GeneralSkillListPopUpView:addLine()
    local function addFunc(startPt, path, parent, skillId) --void|Point,LinePath,Node*,int
        local startRealPt = cc.p( (startPt.x) * gapX, -(startPt.y) * gapY)
        local flag = false
        local pNum = 0
        while not path.m_pathWalkOver do
            path:next()
            local obj = nil
            local count = 0
            local curLines = path:getCurrentPathLine() --table!
            for k, line in pairs(curLines) do --PathLine*
                local x = startRealPt.x + (line.startPt.x - startPt.x) * gapX
                local y = startRealPt.y - line.startPt.y * gapX + 40
                local tag = skillId*100+ pNum*1000 + count
                local bgSprite = CCLoadSprite:createSprite("UI_Skill_line_01.png")--//cd_di_02
                bgSprite:setTag(tag)
                bgSprite:setScaleX((gapX * 1.0 + 20)/ bgSprite:getContentSize().width)
                local z = -1
                local flagRound = false
                if (math.floor(line.startPt.y) ~= math.floor(line.endPt.y)) then
                    bgSprite:setRotation(90)
                    local dy = 10
                    if (line.startPt.y == 0) then
                        dy = -10
                    end
                    --//dy = 0
                    y = y - gapX / 2 + dy
                else
                    flag = true
                    if (line.endPt.x < startPt.x) then
                        x = x - gapX / 2
                    else
                        x = x + gapX / 2
                    end
                    bgSprite:setScaleX((gapX * 1.0 + 5) / bgSprite:getContentSize().width)
                    z = 0
                end

                bgSprite:setPosition(cc.p(x, y))
                parent:addChild(bgSprite, z)
                bgSprite:setAnchorPoint(cc.p(0.5, 0.5))
                if (not line.isOpen) then
                    --//CCCommonUtils:setSpriteGray(bgSprite, true)
                else
                    local spt = CCLoadSprite:createSprite("UI_Skill_line_03.png")
                    spt:setScaleX((gapX * 1.0 +20) / spt:getContentSize().width)
                    spt:setRotation(bgSprite:getRotation())
                    spt:setPosition(bgSprite:getPosition())
                    parent:addChild(spt, 1)
                    spt:setAnchorPoint(cc.p(0.5, 0.5))
                end
                count = count + 1
                pNum = pNum + 1
            end
        end
        if flag then
            local round = CCLoadSprite:createSprite("UI_Skill_line_02.png")
            round:setPosition(cc.p(320-20 - gapX*2, startRealPt.y-40))
            parent:addChild(round, 10)
            round:setAnchorPoint(cc.p(0, 0.5))

            local round2 = CCLoadSprite:createSprite("UI_Skill_line_02.png")
            round2:setPosition(cc.p(320-23, startRealPt.y-40))
            parent:addChild(round2, 10)
            round2:setAnchorPoint(cc.p(0, 0.5))

            local round3 = CCLoadSprite:createSprite("UI_Skill_line_02.png")
            round3:setPosition(cc.p(320+gapX*2-20, startRealPt.y-40))
            parent:addChild(round3, 10)
            round3:setAnchorPoint(cc.p(0, 0.5))
        end
    end

    local i = 0
    local arr = self.m_scrollView:getContainer():getChildren() --table
    local arrNums = table.nums(arr)
    if arrNums <= 0 then
        return 
    end

    local total = arrNums
    while(i < total) do
        local startVector = {} --vector<CCPoint>
        local endVector = {} --vector<CCPoint>
        local relationVector = {} --vector<bool>

        local cell = arr[i + 1] --GeneralSkillCell *
        table.insert(startVector, cc.p(cell.m_info:getProperty("x"), cell.m_info:getProperty("y")))
        local next = cell.m_info:getProperty("next") --vector<std::string> vecTable
        local nextSize = #next
        if (nextSize > 0) then
            local j = 0
            while (j < nextSize) do
                local skillId = tonumber(next[j + 1])
                local nextCell = self.m_scrollView:getContainer():getChildByTag(skillId) --GeneralSkillCell*
                if(nextCell) then
                    table.insert(endVector, cc.p(nextCell.m_info:getProperty("x"), nextCell.m_info:getProperty("y")))
                    if (cell.m_info:getProperty("level") ~= cell.m_info:getProperty("maxLevel")) then
                        table.insert(relationVector, false)
                    else
                        table.insert(relationVector, not nextCell.m_info:call("isLocked", self.selectMapIdx))
                    end
                end
                j = j + 1
            end
        end

        -- Dprint("GeneralSkillListPopUpView addLine() | startVector: size=", #startVector, ", endVector: size=", #endVector)
        -- Dprint("GeneralSkillListPopUpView addLine() dump begin!")
        -- dump(startVector)
        -- dump(endVector)
        -- Dprint("GeneralSkillListPopUpView addLine() dump end!")
        local path = LinePath:create(startVector, endVector, relationVector)
        local skillId = tonumber(cell.m_info:getProperty("skillId"))
        addFunc(cc.p(cell.m_info:getProperty("x"), cell.m_info:getProperty("y")), path, self.m_scrollView, skillId)
        i = i + 1

        startVector = nil
        endVector = nil
        relationVector = nil
    end
end

function GeneralSkillListPopUpView:addLineAni(skillId) --float|int
    local delayTime = 0
    for i = 0, 5, 1 do
        for j = 0, 9, 1 do
            local tag = skillId*100+i*1000+j
            local node = self.m_scrollView:getContainer():getChildByTag(tag)
            if (node ~= nil) then
                local line = CCLoadSprite:createSprite("UI_Skill_line_03.png")
                local lineScale = (gapX * 1.0 + 20) / line:getContentSize().width
                line:setScaleX(0.1)
                line:setOpacity(0)
                local rotation = node:getRotation()
                line:setRotation(rotation)
                -- float与int的比较，不公用了，这里用上下满足即算相等。
                if (math.floor(rotation) == 90 or math.ceil(rotation) == 90) then
                    line:setAnchorPoint(cc.p(0, 0.5))
                    line:setPosition(cc.p(node:getPositionX(), node:getPositionY() + (gapX * 1.0 +20)/2))
                else
                    -- CCLOG("node:getPositionX()=%f",node:getPositionX())
                    line:setAnchorPoint(node:getAnchorPoint())
                    line:setPosition(node:getPosition())
                end
                node:getParent():addChild(line, 1)
                line:runAction(cc.Sequence:create(cc.DelayTime:create(i*0.65),cc.FadeIn:create(0.01),cc.ScaleTo:create(0.5, lineScale,1)))
                delayTime = i*0.65
            end
        end
    end
    return delayTime
end

function GeneralSkillListPopUpView:getPointByIndex(x, y) --Point|int,int
    return cc.p(startX + (x - 1) * gapX - 82, -40-(y) * gapY)
end

function GeneralSkillListPopUpView:setBtnState() 
    self.m_skillResetBtn:setEnabled(true)
    local total = self.m_info:call("getUsePoint", "50000",self.selectMapIdx)
    total = total + self.m_info:call("getUsePoint", "50001",self.selectMapIdx)
    total = total + self.m_info:call("getUsePoint", "50002",self.selectMapIdx)
    if (total<=0) then
        self.m_skillResetBtn:setEnabled(false)
    end
end

function GeneralSkillListPopUpView:delayPlayAni(_time) --void|float
    --//CCCallFuncO* fun2 = CCCallFuncO:create(this, callfuncO_selector(UIComponent:playPowerAniEnd2), nil)
    local delayM1 = cc.DelayTime:create(0.05)
    local scaleToM1 = cc.ScaleTo:create(0.1, 1.2,1.1)
    local scaleToM2 = cc.ScaleTo:create(0.1, 1.0,1.0)
    local seqM = cc.Sequence:create(scaleToM1, scaleToM2)
    local seqM_RP = cc.Repeat:create(seqM, 4)
    self.m_expTxt:runAction(cc.Sequence:create(delayM1, seqM_RP, cc.DelayTime:create(0.3)))
    self.m_countNum = 5

    unscheduleScriptFunc(self.m_entry_playCountPoint)
    self.m_entry_playCountPoint = 0
    self.m_entry_playCountPoint = scheduleScriptFunc(self, self.playCountPoint, 0.3)
    self:playCountPoint(0)
    CCSafeNotificationCenter:postNotification(GENERAL_SKILL_UPDATE)
end

function GeneralSkillListPopUpView:playCountPoint(_time) --void|float
    self.m_lastPoint = self.m_lastPoint + 1
    local maxPoint = GeneralManager:call("getInstance"):call("getTotalFreeSkillPoint", self.m_info, self.selectMapIdx)
    if (self.m_lastPoint >= maxPoint) then
        self.m_lastPoint = maxPoint
    end
    self.m_expTxt:setString(_lang_1("105032", CC_ITOA(self.m_lastPoint)))
    if (self.m_countNum <= 0) then
        unscheduleScriptFunc(self.m_entry_playCountPoint)
        self.m_entry_playCountPoint = 0
        self.m_expTxt:setString(_lang_1("105032", CC_ITOA(maxPoint)))
        self.m_aniContainer:removeAllChildren()
    end
    self.m_countNum = self.m_countNum - 1
end

function GeneralSkillListPopUpView:getGuideNode(_key) --Node*|string
    if (_key == "Skill_guide") then
        return self.m_guideNode
    elseif (_key == "Skill_guide1") then
        return self.m_guideNode1
    end
end

function GeneralSkillListPopUpView:onTouchBegan(x, y)
    --避免穿透
    return true
end

function GeneralSkillListPopUpView:onTouchMoved(x, y)
    --
end

function GeneralSkillListPopUpView:onTouchEnded(x, y)
    --
end

-- 2019-10-25 hyp TableView
-- function GeneralSkillListPopUpView:setTableViewDataSource(tvName, data)
-- 	TableViewSmoker:refreshTableView(self, tvName, data)
-- end

-- function GeneralSkillListPopUpView:cellSizeForTable(tab, idx)
--     if tab == self.ui.m_tbl_tab then
--     	return 128,62
--     end
-- end


-- 初始化城堡等级条件
function GeneralSkillListPopUpView:initCastleCondition() -- 城堡等级条件
    local castle_str = CCCommonUtils:getPropById("99006", "k4")
    self.m_castle_condition_arr = {}
    if castle_str then
        local castle_arr = string.split(castle_str, "|")
        for i, v in ipairs(castle_arr) do
            self.m_castle_condition_arr[i] = tonumber(v)
        end
    else
        -- 可以用于处理旧版条件
    end
end

--[[
    ---------------- checkCastleCondition 判断城堡等级条件 ----------------
    - 参数                  必须(*)/可选(?)   注释     
    - selIndex                  *           选择序号对应self.selectMapIdx， 0-4之间
    - needShowDialog            ?           是否弹出提示框
]]
function GeneralSkillListPopUpView:checkCastleCondition(selIndex, needShowDialog)
    if self.m_castle_condition_arr and #self.m_castle_condition_arr >= selIndex+1 then
        local checkLevel = self.m_castle_condition_arr[selIndex+1] 
        local mainCityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")

        if checkLevel ~= nil and (mainCityLv >= checkLevel or checkLevel <= 0) then
            return true
        else
            if needShowDialog then
                YesNoDialog:call("show", _lang_1("101603", tostring(checkLevel)), nil) -- 101603=城堡等级达到{0}解锁该功能
                return false
            end
        end
    end
    return false
end


-- 初始化vip等级条件
function GeneralSkillListPopUpView:initVipCondition()
    local vip_str = CCCommonUtils:getPropById("99006", "k5")
    self.m_vip_condition_arr = {}
    if vip_str then
        local vip_arr = string.split(vip_str, "|")
        for i, v in ipairs(vip_arr) do
            self.m_vip_condition_arr[i] = tonumber(v)
        end
    else
        -- 可以用于处理旧版条件
    end
end

--[[
    ---------------- checkVipCondition 判断vip等级条件 ----------------
    - 参数                  必须(*)/可选(?)   注释     
    - selIndex                  *           选择序号对应self.selectMapIdx， 0-4之间
    - needShowDialog            ?           是否弹出提示框
]]
function GeneralSkillListPopUpView:checkVipCondition(selIndex, needShowDialog)
    if self.m_vip_condition_arr and #self.m_vip_condition_arr >= selIndex+1 then
        local checkLevel = self.m_vip_condition_arr[selIndex+1] 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        -- local SVIPLevel = playerInfo:getProperty("SVIPLevel")
        local vipPoints = playerInfo:getProperty("vipPoints")
        local vipLevel = VipUtil:call("getVipLevel", vipPoints)

        if checkLevel ~= nil and (vipLevel >= checkLevel or checkLevel <= 0) then
            return true
        else
            if needShowDialog then
                YesNoDialog:call("show", _lang_1("173107", tostring(checkLevel)), nil) --//173107=VIP等级达到{0}级后解锁
                return false
            end
        end
    end
    return false
end


-- 初始化svip等级条件
function GeneralSkillListPopUpView:initSvipCondition()
    local svip_str = CCCommonUtils:getPropById("99006", "k6")
    self.m_svip_condition_arr = {}
    if svip_str then
        local svip_arr = string.split(svip_str, "|")
        for i, v in ipairs(svip_arr) do
            self.m_svip_condition_arr[i] = tonumber(v)
        end
    else
        -- 可以用于处理旧版条件
    end
end

--[[
    ---------------- checkSvipCondition 判断svip等级条件 ----------------
    - 参数                  必须(*)/可选(?)   注释     
    - selIndex                  *           选择序号对应self.selectMapIdx， 0-4之间
    - needShowDialog            ?           是否弹出提示框
]]
function GeneralSkillListPopUpView:checkSvipCondition(selIndex, needShowDialog)
    if self.m_svip_condition_arr and #self.m_svip_condition_arr >= selIndex+1 then
        local checkLevel = self.m_svip_condition_arr[selIndex+1]
        local svipLevel = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("SVIPLevel")

        if checkLevel ~= nil and (svipLevel >= checkLevel or checkLevel <= 0) then
            return true
        else
            if needShowDialog then
                YesNoDialog:call("show", _lang_1("137657", tostring(checkLevel)), nil) --//137657=尊敬的领主大人，您需要达到SVIP{0}才能使用该功能。
                return false
            end
        end
    end
    return false
end

-- 新版技能组按钮
function GeneralSkillListPopUpView:initNewSkillChangeBtn()
    self.m_btn_tab_arr = {}
    self.m_spr_lock_arr = {}
    self.m_spr_clicked_arr = {}
    self.m_title_arr = {}
    for i = 1, SKILL_TAB_BTN_COUNT do
        self.m_btn_tab_arr[i] = self["m_btn_tab_"..i]
        self.m_spr_lock_arr[i] = self["m_spr_lock_"..i]
        self.m_spr_clicked_arr[i] = self["m_spr_clicked_"..i]
        self.m_title_arr[i] = self["m_title_"..i]

        -- 判定是否达到解锁条件
        local checkIndex = i - 1
        local canUnlock = self:checkCastleCondition(checkIndex, false) and self:checkVipCondition(checkIndex, false) and self:checkSvipCondition(checkIndex, false)
        self.m_spr_lock_arr[i]:setVisible(not canUnlock)

        -- 技能组名
        self.m_title_arr[i]:setString(getLang("660911")..i) -- 660911 技能组
    end
end


function GeneralSkillListPopUpView:onChangeName(pSender, pCCControlEvent)
    -- 服务端还没做，先注释掉
    -- local view = Drequire("game.general.GeneralSkillRenameView"):create(self.selectMapIdx)
    -- PopupViewController:addPopupView(view)
end


function GeneralSkillListPopUpView:onCleanup()

    unscheduleScriptFunc(self.m_entry_playUnLockEnd)
    self.m_entry_playUnLockEnd = 0
end 
function GeneralSkillListPopUpView:onClickExchange()
    local view = Drequire("game.general.talentExchange.TalentExchangeView").new()
    PopupViewController:addPopupView(view)
end

return GeneralSkillListPopUpView
