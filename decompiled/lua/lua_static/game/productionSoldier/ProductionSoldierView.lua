--[[ 
	造兵界面
 ]]
local ProductionSoldierView = class("ProductionSoldierView", 
	function()
		return ArcPopupBaseView:call("create", 2)
    end
)
ProductionSoldierView.__index = ProductionSoldierView
local TRAIN_WITH_TIME = 0
local FUN_BUILD_BARRACK = 410000
local FUN_BUILD_BARRACK4 = 426000
local FUN_BUILD_FORT = 416000
local FUN_BUILD_WALL = 419000
local LUCKDAY_EFFECT_3_VALUE =453
local PRODUCT_TRAIN_RES_EFFECT = 167
local TRAP_NUM_MAX_EFFECT = 88
local FORCE_PRODUCT_SPEED_EFFECT = 66
local FORT_PRODUCT_SPEED_EFFECT = 67
local PRODUCT_TRAIN_RES_EFFECT = 167
local PRODUCT_TRAIN_NUM_EFFECT = 131
local LEVEL_SCENE = 0
local FUN_BUILD_BARRACK1 = 423000
local FUN_BUILD_BARRACK2 = 424000
local FUN_BUILD_BARRACK3 = 425000
local FUN_BUILD_BARRACK4 = 426000
local luckyDayNodeTag = 85713
local QID_MAX = 32767
local ARMY_FEED_RESOURCE_1_7 = 389
local SOLDER_BU_MAX_EFF = 761
local SOLDER_QI_MAX_EFF  = 762
local SOLDER_GONG_MAX_EFF = 763
local SOLDER_CHE_MAX_EFF = 764
local BU_FEED = 236
local QI_FEED = 237
local GONG_FEED = 238
local CHE_FEED=  239
local TYPE_FORCE = 1 --步兵
local TYPE_RIDE_SOLDIER = 8 --骑兵
local TYPE_BOW_SOLDIER = 9 --弓兵
local TYPE_CAR_SOLDIER = 10 --车兵
local TYPE_FORT = 2
local GUIDE_TROOP_CRT_ED = "3073500"
local GUIDE_INDEX_CHANGE = "guide_index_change"
local Music_Sfx_click_button = "ui_confirm"
local MSG_QUICK_TROOPS = "msg_quick_troops"
local MSG_QUICK_TROOPS_HARVEST = "msg_quick_troops_harvest"
local LUCKDAY_EFFECT_NOTIFY = "LuckdayActivityEffectNotify"
local MSG_UPDATE_ARMY_DATA = "msg_update_army_data"
local MSG_CITY_RESOURCES_UPDATE = "city_resources_update"
local Music_Sfx_city_train = "city_train"

local T12_BU_XML_ID = 107012 --T12步
local T12_QI_XML_ID = 107111--T12骑
local T12_GONG_XML_ID = 107212 ----T12弓
local T12_CHE_XML_ID = 107312 --T12车

local T12_CHE_TRAIN_NUM = 3543 --   T12车兵训练数量增加{0}
local T12_GONG_TRAIN_NUM = 3544 --  T12弓兵训练数量增加{0}
local T12_BU_TRAIN_NUM = 3545 --  T12步兵训练数量增加{0}
local T12_QI_TRAIN_NUM = 3546 --    T12骑兵训练数量增加{0}

local MAKE_TRAP_STATUS_ID = 800600 --制造陷阱 状态号

local BLUR_SPRITE_TAG = -1000


local EFFECT_NUM_P6 = 666600 --P6兵，造兵增加次数
local EFFECT_NUM_NIGHT = 96000   --14兵，造兵增加次数
local EFFECT_NUM_ANGEL = 96100   --天使兵，造兵增加次数

local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")


local ProductionResCellForLua = Drequire("game.productionSoldier.ProductionResCellForLua")
local trainSoldierController = require("game.productionSoldier.ProductionSoldierController")
local Glory6Manager = require("game.Glory6.Glory6Manager")
local timeGainExplainCtrl = require("game.gainExplain.TimeGainExplainController").getInstance()

---------------------------ProductionSoldierView---Start-------------------------------------
function ProductionSoldierView:create(buildingKey)
	local view = ProductionSoldierView.new()
	--Drequire("game.productionSoldier.productionSoldierView_ui"):create(view,0)
	if view:initView(buildingKey) then 
	 	return view 
	end
end

function ProductionSoldierView:initBase(typeID)
	self.m_build_type = typeID
	self.m_isWaitingSeverRes = nil
	self.m_isShowRefresh = false
	self.m_iMaxAttack = 0
	self.m_iMaxDefence = 0
	self.m_iMaxHP = 0
	self.m_bPlayAniInfo = false
	self.m_bSoldiersInTouch = false
	self.m_curSoldierId = nil
	self.m_reCalCulate = true
	self.m_noTrainEffectNum = 0
end
function ProductionSoldierView:initView(buildingKey)
	CCLoadSprite:call("loadDynamicResourceByName", "restraint_face")
	CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
	CCLoadSprite:call("loadDynamicResourceByName", "glory6")
	CCLoadSprite:call("loadDynamicResourceByName", "AngelArmy")
	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_skill")
	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_body")
	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_head")
	
	local ccbUri = "productionSoldierViewForLua.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end

	node:registerScriptHandler(onNodeEvent)
	self:addChild(node)	
	self.ext_add_cnt = 0
	self.m_upgradeMaxId = 0
	self.m_sendArmyId = nil
	self.m_sendNum = 0
    
	self.angelCtrl = require("game.army.angel.AngelArmyController").getInstance()
	--ArcPopupbaseView
	self:setHDPanelFlag(true)
	self:setIsHDPanel(true)
	self:setContentSize(getWinSize()) 
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 4, true)
    CCLoadSprite:call("loadDynamicResourceByName", "prosoldier_face")
    CCCommonUtilsForLua:setButtonTitle(self.m_restraint, getLang("10300057"))
    self.m_restraint:setVisible(isFunOpenByKey("restraint_switch"))
	self.m_factionDonateLvData = {}

	self:initUICreateObj() --初始化UI创建对象
	self:initCCBCreateObj() --初始化CCB创建对象
	self:initCCBObjContactUIObj() --初始化CCB对象联系UI对象
	self:resetByBuildingId(buildingKey) --根据BuildingId重置,这里m_buildingId其实构造时候已经赋值
	
	self.m_useFortSetting:setVisible(self.m_isFort and CCCommonUtilsForLua:isFunOpenByKey("duel_Trap"))
	self:setFortSetting()
	-- 572020=被决斗是否使用
	self.m_settingDesc:setString(getLang("572020"))

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		-- print("touchHandle", eventType, x, y)
		if eventType == "began" and not tolua.isnull(self) then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			
		else
			if not tolua.isnull(self) then
				self:onTouchEnded(x, y)
			end
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

    -- 造兵界面优化
    self.m_soldierViewOptimize = CCCommonUtilsForLua:isFunOpenByKey("SoldierViewOptimize")
    if self.m_soldierViewOptimize then
        self:updateSceneBackSprite()
        
    end

	self.mv_tmpGold = 0
	self.mv_tmpMGold = 0

	--【Awen】判断祷告礼堂是否解锁
	if CCCommonUtilsForLua:isFunOpenByKey("11_p6_arms") and Glory6Manager.armyData == nil then
		local _buildId = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY_IMPROVE)
		if _buildId > 0 then
			local _buildInfo = FunBuildController:call("getInstance"):call("getFunbuildForLua", _buildId)
			Dprint("ProductionSoldierView:initView", FUN_BUILD_NEWARMY_IMPROVE, _buildId)
			if _buildInfo then
				local gloryUnlockType = _buildInfo:getProperty("gloryUnlockType")
				local gloryUnlockValue = _buildInfo:getProperty("gloryUnlockValue")
				local gloryUnlock = _buildInfo:getProperty("gloryUnlock")
				Dprint("ProductionSoldierView:initView", gloryUnlockType, gloryUnlockValue, gloryUnlock)

				--获取祷告礼堂士兵的强化信息
				if not (gloryUnlock == false and gloryUnlockType ~= "" and gloryUnlockValue ~= "") then
					local cmd = Drequire("game.command.Glory6StrengthenInfoCmd").create()
					cmd:send()
				end
			end
		end
	end

	return true
end


function ProductionSoldierView:initUICreateObj()
	--初始化m_slider
	local sliderW = 280
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "prestige_jindutiao_bg2.png")
	m_sliderBg:setInsetBottom(5)
    m_sliderBg:setInsetLeft(5)
    m_sliderBg:setInsetRight(5)
    m_sliderBg:setInsetTop(5)
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(sliderW/2, 25))
    m_sliderBg:setContentSize(CCSize(sliderW,18))

    local proSp = CCLoadSprite:call("createSprite","pro_soldier_jindutiao2.png")
    local thuSp = CCLoadSprite:call("createSprite","huadongtiao1.png")
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	thuSp:setScaleX(thuSp:getScaleX()*0.77)
    end

    self.m_slider = CCSliderBar:call("createSlider",m_sliderBg, proSp, thuSp)
    self.m_slider:setMinimumValue(0.0)
	self.m_slider:setMaximumValue(1.0)
	self.m_slider:call("setProgressScaleX", sliderW/proSp:getContentSize().width)
	self.m_slider:setTag(1)
	self.m_slider:call("setLimitMoveValueEx", 20)

	self.m_slider:setPosition(ccp(-55,-126))

	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		self.m_slider:setPosition(ccp(-137,-116))
		self.m_slider:setScaleX(2.6)
		self.m_slider:setScaleY(2.0)
	end

	local function valueChanged(pSender)
        self:moveSlider()
    end
    self.m_slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
end


function ProductionSoldierView:initCCBCreateObj()
	self.m_trainMaxBase = 0
	self.m_trainMaxSoldierNum = 0
	self.m_pro = 0
	self.m_pro2 = {1, 1, 1, 1}
	ArmyController:call("getInstance"):call("makeRefreshLimitArmy")

	self.m_woodNode:setVisible(false)
    self.m_foodNode:setVisible(false)
    self.m_ironNode:setVisible(false)
    self.m_stoneNode:setVisible(false)

    self.m_goldIconPosX =  self.m_goldIcon:getPositionX()
    self.m_goldNumPosX = self.m_btnUseGoldTxt:getPositionX()

    local editSize = CCSizeMake(120,30)
    if CCCommonUtilsForLua:call("isIosAndroidPad")then
    	editSize = self.m_useEditNode:getContentSize()
    end

    local winSize = cc.Director:getInstance():getIFWinSize()
    local editpic = CCLoadSprite:call("createScale9Sprite", "frame_text2.png")
    editpic:setContentSize(editSize)
    editpic:setInsetBottom(10)
    editpic:setInsetTop(10)
    editpic:setInsetRight(10)
    editpic:setInsetLeft(10)

    self.m_useEditTxt = CCEditBox:create(editSize, editpic)
    self.m_useEditTxt:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)
    self.m_useEditTxt:setMaxLength(12)
    self.m_useEditTxt:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    self.m_useEditTxt:setPosition(ccp(60,15))

    if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
    	self.m_useEditTxt:setPosition(ccp(editSize.width/2.0,editSize.height/2.0 - 30))
    end
    self.m_useEditNode:addChild(self.m_useEditTxt)
    local function editCB (strEventName,pSender)  
        if tostring(pSender) == "return" then
            -- 当用户点击编辑框的键盘以外的区域，或者键盘的Return按钮被点击时所调用
            self:editBoxReturn()         
        elseif tostring(pSender) == "changed" then
            -- 输入内容改变时调用
            self:editBoxTextChanged()
        end
    end
    self.m_useEditTxt:registerScriptEditBoxHandler(editCB) --输入框的事件，主要有光标移进去，光标移出来，以及输入内容改变等
       
    self.m_useEditNode:setPositionY(-129)

    self.m_sales1Label:setString(getLang("175834"))		--175834=造兵价格：
    self.m_sales2Label:setString("100%")
    self.m_numTxt:setString(getLang("104907",""))		--104907=拥有：{0}

    if not CCCommonUtilsForLua:call("isFlip") then
    	self.m_numValueTxt:setPositionX(self.m_numTxt:getContentSize().width * self.m_numTxt:getScaleX() + self.m_numTxt:getPositionX()-5)
    end
    local add = self:call("getExtendHeightWithoutTop")

    if not (CCCommonUtilsForLua:call("isIosAndroidPad")) then
    	self.m_arcNode:setPosition(ccp(self.m_arcNode:getPositionX()-40, self.m_arcNode:getPositionY()+add/2))
        self.m_soldierNode:setPosition(ccp(self.m_soldierNode:getPositionX(), self.m_soldierNode:getPositionY()+add/2))
        self.m_nodeShortInfo:setPositionY(self.m_nodeShortInfo:getPositionY() + add/4)
    end

    self.m_cdBarNode:setVisible(false)
    --self.m_soldierNode:reorderChild(self.m_soldierBg,-10000)

	local posX, posY = self.m_progrossBar:getPosition()
	local barSize = self.m_progrossBar:getContentSize()
	self.m_barClipNode = CCClipNode:call("create", barSize.width, barSize.height)
	self.m_progrossBar:getParent():addChild(self.m_barClipNode)
	self.m_barClipNode:setAnchorPoint(ccp(0, 0))
	self.m_progrossBar:retain()
	self.m_progrossBar:removeFromParent()
	self.m_barClipNode:addChild(self.m_progrossBar)
	self.m_progrossBar:setPosition(0, 0)
	self.m_progrossBar:release()
	self.m_barClipNode:setPosition(posX, posY)

	--各项属性
	self.m_txtAttack:setString(getLang("103600") .. ": ")
	self.m_txtDefence:setString(getLang("103601") .. ": ")
	self.m_txtHP:setString(getLang("103605") .. ": ")

	--初始化各个条
	self.m_clipHP = self:setNodeClip(self.m_barHP, ccp(0, 0))
	self.m_clipDefense = self:setNodeClip(self.m_barDefence, ccp(0, 0))
	self.m_clipAttack = self:setNodeClip(self.m_barAttack, ccp(0, 0))    
	
	self.m_useFoodTxt:setDimensions(0, 0)
	self.m_useStoneTxt:setDimensions(0, 0)
	self.m_useIronTxt:setDimensions(0, 0)
	self.m_useWoodTxt:setDimensions(0, 0)
	
	self.m_luckyDayLabel = CCLabelIF:call("create","")
	self.m_luckyDayLabel:setVisible(false)
	self.m_luckyDayLabel:call("setAnchorPoint",ccp(0.5,1))
	self.m_luckyDayLabel:call("setColor",cc.c3b(255,0,0))
	local winSize = getWinSize()
	local fortPosx,fortPosy = winSize.width*0.5,0
	if not CCCommonUtilsForLua:call("isIosAndroidPad") then
		local height = self.m_isFort and (winSize.height - 110) or (winSize.height - 85)
		self.m_luckyDayLabel:setPosition(ccp(winSize.width*0.5, height))
		self.m_luckyDayLabel:call("setFontSize",18)
		self.m_luckyDayLabel:call("setDimensions",CCSize(winSize.width-50,0))
		fortPosy = self.m_luckyDayLabel:getPositionY() - 60
	else		
		self.m_luckyDayLabel:setPosition(ccp(winSize.width*0.5,winSize.height - 220))
		self.m_luckyDayLabel:call("setFontSize",40)
		self.m_luckyDayLabel:call("setDimensions",CCSize(winSize.width-100,0))
		fortPosy = self.m_luckyDayLabel:getPositionY() - 100
	end
	self.m_tipsNode_2:getParent():addChild(self.m_luckyDayLabel)
	self.m_nodeFortInfo:setPosition(fortPosx, fortPosy)
end

function ProductionSoldierView:initCCBObjContactUIObj()
	if (self.m_sliderNode and self.m_slider) then
		if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
			self.m_slider:setPosition(ccp(-137, -116))
            self.m_slider:setScaleX(2.6)
            self.m_slider:setScaleY(2.0)
		end
		self.m_sliderNode:addChild(self.m_slider, 1)
	end
end

function ProductionSoldierView:resetByBuildingId(buildingKey)
 	self:resetSomeUI()					-- 重置部分UI
	self:initGameLogic(buildingKey)		-- 初始化游戏逻辑
	self:initLayout()					-- 初始化布局
	self:resetSomeCCBObjByBuildingId()	-- 根据m_buildingId重置局部CCB对象
end

-- 重置部分UI
function ProductionSoldierView:resetSomeUI()
	self:call("setModelLayerOpacity",0)
    if (self.m_nodeBlack) then
    	self.m_nodeBlack:removeFromParent()
    	self.m_nodeBlack = nil
    end

    if self.m_arcScroll then
    	self.m_arcScroll:removeFromParent()
    	self.m_arcScroll = nil
    end 

    if self.m_nodeBlack then
    	self.m_nodeBlack:removeFromParent()
    	self.m_nodeBlack = nil
    end
end

function ProductionSoldierView:setNodeClip(pNode, pAnchor)
	local posX, posY = pNode:getPosition()
	local size = pNode:getContentSize()
	local pClipNode = CCClipNode:call("create", size.width, size.height)
	pNode:getParent():addChild(pClipNode)
	pClipNode:setAnchorPoint(pAnchor)
	pNode:retain()
	pNode:removeFromParent()
	pClipNode:addChild(pNode)
	pNode:setPosition(0, 0)
	pNode:release()
	pClipNode:setPosition(posX, posY)
	return pClipNode
end

function ProductionSoldierView:refreshTrapDetailInfo()
	self.m_nodeFortInfo:setVisible(self:isFortInfoAllowShow())
	if self.m_isFort then 
		local armyInfo = self:getCurArmy()	
		local armyId = armyInfo:getProperty("armyId")
		local formatText = "<s 16><c 939393ff>%s: <s 16><c ecdcaaff>%s"
		local text = string.format(formatText, getLang("103600"), CC_CMDITOA(armyInfo:getProperty("attack")))
		local attack = IFHyperlinkText:call("create",text,self.m_nodeAttack:getContentSize(), false, false)
    	attack:setAnchorPoint(0,0)
    	self.m_nodeAttack:removeAllChildren()
    	self.m_nodeAttack:addChild(attack)

    	local range = armyInfo:getProperty("range")/10;
		text = string.format(formatText, getLang("103603"), CC_CMDITOA(math.max(range, 1)))
    	local attackDis = IFHyperlinkText:call("create",text,self.m_nodeAttackDis:getContentSize(), false, false)
    	attackDis:setAnchorPoint(0,0)
    	self.m_nodeAttackDis:removeAllChildren()
    	self.m_nodeAttackDis:addChild(attackDis)

    	local powerStr = string.format("%.1f",armyInfo:getProperty("power"))
		text = string.format(formatText, getLang("105034"), powerStr)--105034=战斗力
    	local fight = IFHyperlinkText:call("create",text,self.m_nodeFight:getContentSize(), false, false)
    	fight:setAnchorPoint(0,0)
    	self.m_nodeFight:removeAllChildren()
    	self.m_nodeFight:addChild(fight)

		local fun_trapBuff = FunOpenController:isUnlock("fun_trapBuff")
		if fun_trapBuff then
			local strEff = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "effect_des"))
			text = string.format(formatText, getLang("103645"), strEff)--103645=功能
			local attackEff = IFHyperlinkText:call("create",text,self.m_nodeAttackEff:getContentSize(), false, false)
			attackEff:setAnchorPoint(0,1)
			attackEff:setPositionY(self.m_nodeAttackEff:getContentSize().height)
			self.m_nodeAttackEff:removeAllChildren()
			self.m_nodeAttackEff:addChild(attackEff)
		end

    	local strKill = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "kill_des"))
		text = string.format(formatText, getLang("103644"), strKill)--103644=克制目标
    	local kill = IFHyperlinkText:call("create",text,self.m_nodeKill:getContentSize(), false, false)
    	kill:setAnchorPoint(0,0)
    	self.m_nodeKill:removeAllChildren()
    	self.m_nodeKill:addChild(kill)

		--刷新 陷阱  当前效果
		if fun_trapBuff and CCCommonUtilsForLua:call("isFunOpenByKey", "fun_trap_6_show") then
			self.m_nodeTrap:setVisible(true)

            local effectName = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "effect_name")
            --  是不是配置中需要 (只有特殊配置的陷阱  才能 使用制造次数加成道具 )
            self.isSpecialTrap = (effectName ~= "")

            if effectName == "" then 
            	self.m_nodeTrap:setVisible(false)
            	return 
            end 
         
			local maxEffect = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "max_num")
			local curEffect = armyInfo:getProperty("free") + armyInfo:getProperty("march")	
			
			local pro = curEffect/maxEffect
			if pro > 1 then
				pro = 1
			end
	        self.m_curEffectPro:setScaleX(pro)
	        self.m_lbProgresssMax:setString("/"..maxEffect)
	        self.m_lbProgresssCur:setString(curEffect)
	        local color = pro < 1 and cc.RED or cc.WHITE
	        self.m_lbProgresssCur:setColor(color)
             
            local curValue = 0
	        local  maxValue = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "max_value")
            local effectNum = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "effect_num")
            --计算 多少个陷阱生效多少值  effect_num="50;0.01"  
            local effectNumV = string.split(effectNum,";")
            if #effectNumV >=2 then
                curValue = math.floor(curEffect/effectNumV[1])*effectNumV[2] 
                if curValue > tonumber(maxValue) then
                	curValue = tonumber(maxValue)
                end
            end

            --Dprint("refreshTrapDetailInfo------",curEffect,maxEffect,curValue,maxValue)
            local node = self.m_nodeTrap:getChildByName("richtextEffect")
            if(node) then
                 node:removeFromParent()
            end        
            local text = getLang("9700549",getLang(effectName),curValue.."%",maxValue.."%")
            local richtextEffect = IFHyperlinkText:call("create","<s 19>"..text,cc.size(450,0))
		    if richtextEffect then
				richtextEffect:setAnchorPoint(cc.p(0,0.5))
				self.m_nodeTrap:addChild(richtextEffect)
				richtextEffect:setPositionY(-richtextEffect:getContentSize().height)
				richtextEffect:setName("richtextEffect")
		    end           
		end
	end
end


-- 按指定字段排序
function ProductionSoldierView:sortTmpArrayByLv(arr,m_lvOrderSet)
    local compare = function (armgId1, armgId2)
        local lvRank1 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId1, "level_rank")) or 0
        local lvRank2 = tonumber(CCCommonUtilsForLua:getPropByIdGroup("arms", armgId2, "level_rank")) or 0
        -- true代表升序 false降序
        if m_lvOrderSet then
            return lvRank1 < lvRank2
        else 
            return lvRank2 < lvRank1
        end
    end
    
    table.sort(arr, compare)
end


function ProductionSoldierView:initGameLogic(buildingKey)
	self.m_buildingId = tonumber(buildingKey)
	self.m_guideKey = ""
	self.m_isFort = math.floor(self.m_buildingId/1000) == FUN_BUILD_FORT --m_isFort 表示是造兵还是造陷阱
   
	self.m_resIndex = math.floor(self.m_buildingId/1000000) - 423 + 200
    Dprint(" ProductionSoldierView:initGameLogic  self.m_isFort",self.m_isFort,self.m_buildingId)

	self.buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingId)

	local open_arms = self.buildInfo:getProperty("open_arms")
	self.m_openArms = open_arms

	self.m_buildingName = self.buildInfo:getProperty("name")
	self.m_buildingStarLv = self.buildInfo:getProperty("starNum")
	self.m_buildingUuid = self.buildInfo:getProperty("uuid")
	self.m_buildingLevel = self.buildInfo:getProperty("level") + self.m_buildingStarLv
	self.m_bPlayAniInfo = false
	self.m_bSoldiersInTouch = false


	self.m_pos = 0
	local maxOpenLevel = 0
	self.m_willNum = -1
	self.m_armyIds = ArmyController:call("getInstance"):call("getCreateSoldierIds",open_arms,self.m_isFort)
	self:sortTmpArrayByLv(self.m_armyIds,false)
	for index = #self.m_armyIds,1, -1 do
		local curIds = self.m_armyIds[index]
		if self.m_isFort then
			local fortList = GlobalData:call("shared"):getProperty("fortList")
			local ainfo = fortList[tostring(curIds)]
			local getLockLevel = ainfo:getProperty("unlockLevel")
			if self.m_buildingLevel >= getLockLevel and getLockLevel >= maxOpenLevel then
				self.m_pos = index
				maxOpenLevel = getLockLevel
			end
		else
			local armyList = GlobalData:call("shared"):getProperty("armyList")
			local ainfo = armyList[curIds]
			local getLockLevel = ainfo:getProperty("unlockLevel")
			if self.m_buildingLevel >= getLockLevel and getLockLevel >= maxOpenLevel then
				self.m_pos = index
				maxOpenLevel = getLockLevel
			end
		end
	end
	
	if self.m_buildingId > 1000 then
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local key = playerInfo:getProperty("uid").."_"..CC_ITOA(math.floor(self.m_buildingId/1000))
		local defSoldier = CCUserDefault:sharedUserDefault():getStringForKey(key, "")

		if defSoldier ~= "" then
			local i = #self.m_armyIds
			while i > 1 do
				if defSoldier == self.m_armyIds[i] then
					self.m_pos = i

				end
				i = i - 1
			end
			if self.m_pos <= 0 then
				self.m_pos = 1
			end
		end
	end
	self.m_armyId = self.m_armyIds[self.m_pos]
	-- while self.m_soldierLock == nil or self.m_soldierLock == true do
	-- 	self.m_armyId = self.m_armyIds[self.m_pos]
	-- 	self:setSoliderIsLock()
	-- 	if self.m_soldierLock then
	-- 		self.m_pos = self.m_pos + 1
	-- 		self.m_armyId = self.m_armyIds[self.m_pos]
	-- 	end
	-- end
	return
end

--这里针对15～ 18兵种，判断是否为新兵
function ProductionSoldierView:isNewArmy(armyId)
	local level  = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "level") or 0) 
	return level >14
end 

function ProductionSoldierView:isAngleArmy(armyId)
	local level  = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "level")) 
	return level == 14
end 
--判断是否为army6兵种
function ProductionSoldierView:isGlory6(armyId)

	local level  = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", armyId, "level")) 
    
	if level == 13 or level == 14 then
		return true
	end
	return false

end 


function ProductionSoldierView:getGlory6TrainMax(forceClear)
	local buildKey = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY)
	return Glory6Manager.getTrainMax(buildKey, self.m_armyId, forceClear)
end

function ProductionSoldierView:canShowArmyUpgrade()
	-- 从高到低遍历，找出能升级的最高等级士兵id
	-- 注意的是：p6兵不可以升级，但是这里并不需要特殊处理，因为普通造兵界面不存在p6兵（new_arms=1的兵），只有戒律大厅才可以造p6兵
	if self.m_numValueTxt:getString() == "0" then
		return false
	end
	if self.m_upgradeMaxId == 0 then
		for index = #self.m_armyIds,1, -1 do
			local curIds = self.m_armyIds[index]
			local armyList = GlobalData:call("shared"):getProperty("armyList")
			local ainfo = armyList[curIds]
			local isLocked = ainfo:call("isLocked",self.m_buildingLevel)
			if not isLocked then
				self.m_upgradeMaxId = curIds
			end
		end
	end

    local maxLevel = tonumber(CCCommonUtilsForLua:call("getPropById", self.m_upgradeMaxId, "level"))
    local nowLevel = tonumber(CCCommonUtilsForLua:call("getPropById", self.m_armyId, "level"))

    if nil ~= maxLevel and nil ~= nowLevel and nowLevel < 19 and nowLevel < maxLevel then
        return true
    else
        return false
    end
end

function ProductionSoldierView:refreshOneTrainNumTextP6(resType, needResNum, curResNum, txt, luckyReduce)
	local useGold = 0
	local tmpResNum = needResNum
	 
	if not txt then 
		return 0
	end 
	if luckyReduce > 0 then
		tmpResNum = math.ceil(needResNum * (1 - luckyReduce))
	end

	if tmpResNum > curResNum then
		txt:setColor(cc.c3b(255, 0, 0))
		self.m_notEnoughRes = true

		if resType >= 0 then
			useGold = CCCommonUtilsForLua:call("getResGlodByType", resType, tmpResNum - curResNum)
		end
	else
		txt:setColor(cc.c3b(254, 251, 0))
	end

	txt:setString(CC_ITOA_K(math.floor(tmpResNum)))

	if luckyReduce > 0 then
		local params = {}
		params.lbl = txt
		params.showType = 2
		params.value = CC_ITOA_K(math.floor(tmpResNum))
		params.isEnough = curResNum >= tmpResNum
		params.fontSize = 18
		params.anchor = ccp(0.5, 0.5)
		params.posX = 0
		setLabelReduceX(params)
		
		txt:setString(CC_ITOA_K(needResNum))
	else
		local params = {}
		params.lbl = txt
		params.showType = 0
		setLabelReduceX(params)
	end

	return useGold
end

function ProductionSoldierView:refreshTrainNumTextP6(num,isAngleArmy)

	local buildKey = FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_NEWARMY)
	local buildInfo = FunBuildController:call("getFunbuildForLua", buildKey)
	local m_buildingUuid = buildInfo:getProperty("uuid")
	
	local effectValue = Glory6Manager.getTrainResEffect(m_buildingUuid)
	local pro = math.max(1 - effectValue, 0.001)

    local group = self.angelCtrl:getSpecialArmyGroup(self.m_armyId)
    local pro2 = 1
    if not isAngleArmy or (isAngleArmy and group == SpecialArmyGroup.ANGEL_ARMY) then
        local effectValue2 = Glory6Manager.getTrainResEffectForSpecialArmy(isAngleArmy)
        pro2 = 1/(1 + effectValue2)
    end

	local armyInfo = self:getCurArmy()
	local woodNum = armyInfo:getProperty("wood") * num * pro * pro2
	local foodNum = armyInfo:getProperty("food") * num * pro * pro2
	local stoneNum = armyInfo:getProperty("stone") * num * pro * pro2
	local ironNum = armyInfo:getProperty("iron") * num * pro * pro2
	local itemNum = Glory6Manager.getTrainFineIron(self.m_armyId, num)

	self.m_notEnoughRes = false

	local useGold = 0
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")
	local toolInfo = ToolController:call("getToolInfoByIdForLua", 211508)
	local total_fine_iron = toolInfo:call("getCNT")

	local luckyReduce = 0
	local p6_luckyday_training = CCCommonUtilsForLua:isFunOpenByKey("p6_luckyday_training")
	if p6_luckyday_training then
		luckyReduce = CCCommonUtilsForLua:call("getEffectValueByNum", 453) / 100
	end

	local free = armyInfo:getProperty("free")
	local march = armyInfo:getProperty("march")
	local total = free + march
	self.m_numValueTxt:setString(CC_CMDITOAL(total))

	-- --大天使幸运日
	-- if self.luckyAngelReduce then
	-- 	luckyReduce =  1 - self.luckyAngelReduce
	-- end

	useGold = useGold + self:refreshOneTrainNumTextP6(WorldResourceType.Wood, woodNum, totalWood, self.m_useWoodTxt, luckyReduce)
	useGold = useGold + self:refreshOneTrainNumTextP6(WorldResourceType.Stone, stoneNum, totalStone, self.m_useStoneTxt, luckyReduce)
	useGold = useGold + self:refreshOneTrainNumTextP6(WorldResourceType.Iron, ironNum, totalIron, self.m_useIronTxt, luckyReduce)
	useGold = useGold + self:refreshOneTrainNumTextP6(WorldResourceType.Food, foodNum, totalFood, self.m_useFoodTxt, luckyReduce)
	--幸运日作用号跟精铁作用号互斥 减少效果0
	self:refreshOneTrainNumTextP6(-1, itemNum, total_fine_iron, self.m_useItemTxt, 0)


	self.m_resNeedMap = {}
	self.m_resNeedMap[WorldResourceType.Wood] = woodNum
	self.m_resNeedMap[WorldResourceType.Stone] = stoneNum
	self.m_resNeedMap[WorldResourceType.Iron] = ironNum
	self.m_resNeedMap[WorldResourceType.Food] = foodNum
	self.m_resNeedMap[WorldResourceType.FineIron] = itemNum
	
	
	local addItem = nil 
	if isAngleArmy then
	    local items = CCCommonUtilsForLua:call("getPropByIdGroup","arms", self.m_armyId, "items")
		local itemConfig = string.split(items, ";")
		if #itemConfig >= 2 then
			local itemId = atoi(itemConfig[1])
			local tInfo = ToolController:call("getToolInfoByIdForLua", itemId)
			local tIcon = CCLoadSprite:call("getSF", string.format("%s.png", tInfo:getProperty("icon")))
			if tIcon then
				self.m_sprItem2:setSpriteFrame(tIcon)
				CCCommonUtilsForLua:call('setSpriteMaxSize', self.m_sprItem2, 38) 
			end
			local tCount = tInfo:call("getCNT")
			itemNum = atoi(itemConfig[2]) * num
			self:refreshOneTrainNumTextP6(-1, itemNum, tCount, self.m_useItem2Txt, 0)
			self.m_resNeedMap[itemId] = itemNum
			addItem = itemId
		else
			self:refreshOneTrainNumTextP6(-1, 0, 0, self.m_useItem2Txt, 0)
		end
	end

	for k,v in pairs(self.m_resNeedMap) do
		local resTotal = 0
		if k==WorldResourceType.Wood then
			resTotal = resourceInfo:call("totalWood")
		elseif k==WorldResourceType.Stone then
			resTotal = resourceInfo:call("totalStone")
		elseif k==WorldResourceType.Iron then
			resTotal = resourceInfo:call("totalIron")
		elseif k==WorldResourceType.Food then
			resTotal = resourceInfo:call("totalFood")
		else
			resTotal = ToolController:call("getToolInfoByIdForLua", k):call("getCNT")
		end

		local c_num = self.m_resNeedMap[k]
		self.luckyReduce =  CCCommonUtilsForLua:call("getEffectValueByNum",LUCKDAY_EFFECT_3_VALUE)/100
		local c_luckyReduce = self.luckyReduce
		if tonumber(k) == WorldResourceType.FineIron then -- 幸运日作用号跟精铁作用号互斥
			c_luckyReduce = 0
		end

		if self.m_resCellMap ==nil then self.m_resCellMap ={} end
		if self.m_resCellMap[k] ==nil then
			local cellNode = ProductionResCellForLua.new():create(k, true)
			cellNode:setData(c_num,resTotal,c_luckyReduce)
			self.m_resCellMap[k] = cellNode
		else
			self.m_resCellMap[k]:setData(c_num,resTotal,c_luckyReduce)
		end
		
        if self.m_soldierViewOptimize and self.m_resCellMap[k] then
            self.m_resCellMap[k]:setVisible(c_num > 0)
        end
	end

    -- if self.m_soldierViewOptimize then
    --     self:updateResPosition()
    -- end
	self.m_useEditTxt:setText(CC_CMDITOA(num))

	local time = self:getTrainTime(num)
	local timeStr = format_time(time)
	self.m_timeTxt:setString(timeStr)

	local buildType = math.floor(buildKey / 1000)
	local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", buildType)
	local _tmpGold = CCCommonUtilsForLua:call("getGoldByTime", time, qType) + useGold

	local txtSize = self.m_btnUseGoldTxt:getContentSize()
	local scalex = self.m_btnUseGoldTxt:getScaleX()
	local offx = txtSize.width * scalex / 2
	self.m_goldIcon:setPositionX(self.m_goldIconPosX - offx)
	self.m_btnUseGoldTxt:setPositionX(self.m_goldNumPosX - offx)
	self.m_btnUseGoldTxt:setString(CC_ITOA(_tmpGold))

	self.m_newIcon:setVisible(false)

	local unlockLevel = armyInfo:getProperty("unlockLevel")
	local armyId = armyInfo:getProperty("armyId")
	if (self.m_buildingLevel >= unlockLevel) then
		local newKey = CCUserDefault:sharedUserDefault():getStringForKey(armyId, "")
		if (newKey == 1) then
			self.m_newIcon:setVisible(true)
		end
	end

	local trainMax = self:getTrainMax()
	if (trainMax > 0 and self.m_buildingLevel >= unlockLevel) then
		self.m_immediateBtn:setEnabled(true)
		self.m_trainBtn:setEnabled(true)
	else
		self.m_immediateBtn:setEnabled(false)
		self.m_trainBtn:setEnabled(false)
	end
       
	    local effectTxt = "123511"
    	local useEffectTip = "4249200"
       
		self.m_effTxt:setString("")
		self.m_useAddEftTip:setString("")
	--if  self:isGlory6(armyId) then
		local groupId = self:getEffectId()
		 local cnt = ToolController:call("getCntProductionForLua", tostring(groupId))

		local addY = 30
		if CCCommonUtilsForLua:call("isIosAndroidPad")then
    		addY = 60
    	end

    	if cnt>0 then
			self.ext_add_cnt = cnt
			self.m_effTxt:setString(getLang(effectTxt,CC_ITOA(cnt)))

			local p_width = (self.m_effTxt:getContentSize().width)/2+addY
			local width_max = (cc.Director:getInstance():getIFWinSize().width)/2 - 30

			if p_width >= width_max then
				p_width = width_max
			end
			self.m_getAddEftToolBtn:setPositionX(p_width)
			self.m_useAddEftTip:setString("")
		else
			self.m_effTxt:setString("")
			self.m_useAddEftTip:setString(getLang(useEffectTip))
			local p_width = (self.m_useAddEftTip:getContentSize().width)/2+addY
			local width_max = (cc.Director:getInstance():getIFWinSize().width)/2 - 30

			if p_width >= width_max then
				p_width = width_max
			end
			self.m_getAddEftToolBtn:setPositionX(p_width)
		end

	--end 
	--self:updateEffTxt()
end
-- 根据m_buildingId重置局部CCB对象
function ProductionSoldierView:resetSomeCCBObjByBuildingId()
	if self.m_isFort then
		self.m_btnTitle1:setString(getLang("102128"))
		self.m_trainBtn_Lab:setString(getLang("102126"))
		self.m_fortLimitTxt:setString(getLang("102143"))

		self.m_fortLimitTxt:setVisible(false)
		self.m_nodeShortInfo:setVisible(false)
		self.m_title_sprite_bg:setVisible(false)
          
	else 
		self.m_fortLimitTxt:setVisible(true)
		self.m_btnTitle1:setString(getLang("102132"))
		self.m_trainBtn_Lab:setString(getLang("102131"))

		if (CCCommonUtilsForLua:call("isIosAndroidPad")) then
			self.m_nodeDetail:setPositionY(self.m_soldierNode:getPositionY()+920)
			self.m_resSalesNode:setPositionY(self.m_nodeDetail:getPositionY()+80)
		else
			self.m_nodeDetail:setPositionY(self.m_soldierNode:getPositionY()+350)
			self.m_resSalesNode:setPositionY(self.m_nodeDetail:getPositionY()+50)
		end

	end
	self.m_fortHelpBtn:setVisible(self.m_isFort)
	self.haveClick = false
    
    -- 训练数目的滑条
    self.m_invalideSlider = false
    self.m_slider:setValue(1)
    
    -- 石台
    self.m_soldierBg:setVisible(false)
    
    -- 训练士兵的剩余时间显示
    self.m_qid = QID_MAX
    self.m_cdBarNode:setVisible(false)
    self.m_bottomNode:setVisible(true)
    self.m_resNode:setVisible(true)
    self.m_resNeedNode:setVisible(true)

    local buildType = math.floor(self.m_buildingId/1000)
    local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType",buildType)
    if qType~= -1 then
    	self.m_qid = QueueController:call("getMinTimeQidByType", qType)
		if (self.m_qid ~= QID_MAX) then
			local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
			local qInfo = allQueuesInfo[self.m_qid]
			local itemId = QueueController:call("getItemId", qInfo:getProperty("key"))
			local name = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
			self.m_nameText:setString(name)
			self.m_cdBtnTxt:setString(getLang("104903"))

			self.m_cdBarNode:setVisible(true)
			self.m_bottomNode:setVisible(false)
			self.m_resNode:setVisible(false)
			self.m_resNeedNode:setVisible(false)
		end
    end

    -- 资源图标先隐藏,等设置好位置再显示
    self.m_makeResNode:setVisible(false)
    self.m_stoneNode:setVisible(false)
    self.m_ironNode:setVisible(false)

    -- 设置资源图标位置
    local mlv = tonumber(FunBuildController:call("getInstance"):call("getMainCityLv"))
    local fbc_building_base_k4 = tonumber(FunBuildController:call("getInstance"):getProperty("building_base_k4"))
    local fbc_building_base_k3 = tonumber(FunBuildController:call("getInstance"):getProperty("building_base_k3"))
    if mlv < fbc_building_base_k3 and mlv < fbc_building_base_k4 then
    	self.m_makeResNode:setPositionX(-90)
    	if CCCommonUtilsForLua:call("isIosAndroidPad") then
    		self.m_makeResNode:setPositionX(232.4)
    	end

    elseif mlv >= fbc_building_base_k3 and mlv < fbc_building_base_k4 then
		self.m_ironNode:setPosition(282.0, 0)
    	self.m_makeResNode:setPositionX(-173)
    	if CCCommonUtilsForLua :call("isIosAndroidPad") then
    		self.m_ironNode:setPosition(244.8,47.5)
    		self.m_makeResNode:setPositionX(72.4)
    	end


    elseif mlv >= fbc_building_base_k4 and mlv < fbc_building_base_k3 then
    	self.m_stoneNode:setPosition(282.0,0)
    	self.m_makeResNode:setPositionX(-173)
    	if CCCommonUtilsForLua:call("isIosAndroidPad") then
    		self.m_stoneNode:setPosition(244.8,46.1)
    		self.m_makeResNode:setPositionX(72.4)
    	end

    else
    	self.m_makeResNode:setPositionX(-219)
    	self.m_ironNode:setPosition(282,0)
    	self.m_stoneNode:setPosition(401,0)

    	if CCCommonUtilsForLua:call("isIosAndroidPad") then
    		self.m_makeResNode:setPositionX(-94.6)
    		self.m_ironNode:setPositionX(244.8)
    		self.m_stoneNode:setPosition(571.6,46.1)
    		self.m_ironNode:setPositionY(47.5)
    	end
    end

    if CCCommonUtilsForLua:call("isFlip") then
    	local sumWidth = 438
    	if CCCommonUtilsForLua:call("isIosAndroidPad") then
    		sumWidth = 156
    		self.m_ironNode:setPositionY(self.m_woodNode:getPositionY())
            self.m_stoneNode:setPositionY(self.m_woodNode:getPositionY())
            self.m_ironNode:setPositionX(self.m_ironNode:getPositionX() - 300)
            self.m_stoneNode:setPositionX(self.m_stoneNode:getPositionX() - 900)

        else
        	self.m_ironNode:setPositionX(sumWidth - self.m_ironNode:getPositionX())
            self.m_stoneNode:setPositionX(sumWidth- self.m_stoneNode:getPositionX())
    	end
    end

    local offset = 20
    if CCCommonUtilsForLua:call("isIosAndroidPad") then 
    	offset = 30
    	self.m_foodNode:setPositionY(70)
        self.m_woodNode:setPositionY(70)
    end

    if CCCommonUtilsForLua:call("checkBeIphoneX") then 
    	self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY()+ Cocos_iPhoneXBottomSpace)
    	self.m_resNode:setPositionY(self.m_resNode:getPositionY()+Cocos_iPhoneXBottomSpace) 
    end
	
    self.m_ironNode:setPositionY(self.m_ironNode:getPositionY() + offset)
    self.m_stoneNode:setPositionY(self.m_stoneNode:getPositionY() + offset)

    -- 士兵图片
    self.m_soldierIconNode:removeAllChildren()
end


function ProductionSoldierView:initLayout()
	self.m_bIsLoadResOk2 = false

	if not self.m_isFort then
		CCLoadSprite:call("doResourceByCommonIndex", 200, true)
        CCLoadSprite:call("doResourceByCommonIndex", 202, true)
	else
		--self:AsyLoadRes2(nil)
		--创建富文本
		if CCCommonUtilsForLua:call("isFunOpenByKey", "fun_trap_6_show") then
			
		    self.m_lbCurEffect:setString(getLang("9700539"))

		end
		
	end
end


function ProductionSoldierView:getTrainMax()
	--return trainSoldierController:getTrainMax(self.m_buildingId, self.m_armyId)
	return self.m_trainMaxSoldierNum
end


function ProductionSoldierView:getTrainTime(trainNum )
	local m_info = self:getCurArmy()
	local ArmyCtl = ArmyController:call('getInstance')
	local trainTime = ArmyCtl:call('getTrainTime',trainNum,m_info,self.m_buildingUuid)
	return trainTime
end

function ProductionSoldierView:sort(armyId1, armyId2)
	-- body
end

function ProductionSoldierView:operateRes()

    self:operateResForObj()
	self.m_bGoOperateRes = true


end

--操作资源-士兵\陷阱
function ProductionSoldierView:operateResForObj()
	self:resetResNeedNode()
	self:refresh()
	if not self.m_bIsLoadResOk2 then
		self:AsyLoadRes(nil)
		if self.m_arcScroll == nil then
			local m_arcArmys = CCArray:create()
			--hanxiao tips arcsrcollView转Lua
			if (self.m_isFort) then
				local fortList = GlobalData:call("shared"):getProperty("fortList")
				for i=1,#self.m_armyIds do
					local aInfo = fortList[self.m_armyIds[i]]
					local name = string.format("%s",aInfo:call("getName"))
					local icon = aInfo:call("getBodyIcon")
					local isLocked = aInfo:call("isLocked",self.m_buildingLevel)
					local armyId = aInfo:getProperty("armyId")
					local info = ArcInfo:call("create",i-1,name,icon,isLocked,110,-1)
					m_arcArmys:addObject(info)
				end
			else
				local armyList = GlobalData:call("shared"):getProperty("armyList")
				for i=1,#self.m_armyIds do
					local aInfo = armyList[self.m_armyIds[i]]
					local name = string.format("%s",aInfo:call("getName"))
					local icon = aInfo:call("getHeadIcon")
					local isLocked = aInfo:call("isLocked",self.m_buildingLevel)
					local armyId = aInfo:getProperty("armyId")
					local info = ArcInfo:call("create",i-1,name,icon,isLocked,110,204,armyId)

					m_arcArmys:addObject(info)
				end
			end
			self.m_arcScroll = ArcScrollView:call("create",m_arcArmys,2,self.m_pos-1,self.m_buildingStarLv)
		end

	end

	
	if self.m_willNum > 0 then
		self:updateSoldierIdAndNum(self.m_willArmyId,self.m_willNum)
	else
		self:resetResNeedNode()
		self:refresh()
	end
	self.m_arcScroll = tolua.cast(self.m_arcScroll, "cc.Node")
	self.m_arcNode:addChild(self.m_arcScroll)	
end

-- function ProductionSoldierView:AsyLoadRes2(type) --这个方法吗目前没调用先注释
-- 	self.m_bIsLoadResOk2 = true
-- 	if not self.m_bGoOperateRes then return end
-- 	self:operateResForObj()
-- end

function ProductionSoldierView:updateSceneBackSprite()
    if self:getChildByTag(BLUR_SPRITE_TAG) then
        return
    end
    
    local delayTime = cc.DelayTime:create(0.1)
    local callfun = cc.CallFunc:create(function()
        local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
        if layer then
            CCCommonUtilsForLua:call("createBlurSprite", layer, 20)
        end
    end)
    self:runAction(cc.Sequence:create(delayTime, callfun))
end

function ProductionSoldierView:refreshSceneBackSprite(obj)
    if self:getChildByTag(BLUR_SPRITE_TAG) then
        return
    end

    local sprite = tolua.cast(obj, "cc.Sprite")
    sprite:setTag(BLUR_SPRITE_TAG)
    self:addChild(sprite, -1)
end

function ProductionSoldierView:onEnter()
	self:update(1.0)
	self:schedule()
	if not self.m_isFort then
		self.m_trainMaxBase = 0
		self:makeTrainMaxSoldierNum() --重新计算一次造兵上限
		self.m_begArmyId = self.m_armyId
		dump(m_begArmyId,"m_begArmyId---")
		--self:update(dt)
		self:initShortInfo()
		self:refresh()
		local function callback1(pObj) self:refreshLuckyDayState(pObj) end
		local handler1 = self:registerHandler(callback1)
		CCSafeNotificationCenter:registerScriptObserver(self, handler1, "LuckdayActivityEffectNotify")
	elseif self.m_isFort and  CCCommonUtilsForLua:call("isFunOpenByKey", "fun_trap_6_show") then
          self:makeTrainMaxSoldierNum()
		  self.m_armyTypeIcon:setVisible(false)
	end
	self:operateRes()
    UIComponent:call("showResourceBar", true)
	local function callback2(pObj) self:refresh(pObj) end
	local function callback3(pObj) self:refreshResource(pObj) end
	local function callback4(pObj) self:immediatelyHarvestFinish(pObj) end
	local function callback5(pObj) self:arcButtonClick(pObj) end
	local function callback6(pObj) self:immediatelyFinishHandle(pObj) end
	local function callback7(pObj) self:immediatelyFinishFortHandle(pObj) end
	local function callback8(pObj) self:sendCommandCB(pObj) end

	local handler2 = self:registerHandler(callback2)
	local handler3 = self:registerHandler(callback3)
	local handler4 = self:registerHandler(callback4)
	local handler5 = self:registerHandler(callback5)
	local handler6 = self:registerHandler(callback6)
	local handler7 = self:registerHandler(callback7)
	local handler8 = self:registerHandler(callback8)

	CCSafeNotificationCenter:registerScriptObserver(self, handler2, MSG_UPDATE_ARMY_DATA)
	CCSafeNotificationCenter:registerScriptObserver(self, handler3, MSG_CITY_RESOURCES_UPDATE)
	CCSafeNotificationCenter:registerScriptObserver(self, handler4, MSG_QUICK_TROOPS_HARVEST)
	CCSafeNotificationCenter:registerScriptObserver(self,handler5,"arcButtonClick_ON")
	CCSafeNotificationCenter:registerScriptObserver(self, handler6, "train.soldier.immediately")
	CCSafeNotificationCenter:registerScriptObserver(self,handler7,"train.fort.immediately")
	CCSafeNotificationCenter:registerScriptObserver(self,handler8,"useMultySpeed_Fort")
	CCSafeNotificationCenter:registerScriptObserver(self,handler8,"useMultySpeed_Soldier")
	registerScriptObserver(self, self.setFortSetting, "ProductionSoldierView:setFortSetting")
    registerScriptObserver(self, self.refreshSceneBackSprite, "CCCommonUtils::createBlurSprite")
	require("game.controller.MultySpeedController").getInstance():resetStatus() 	--重置一下状态
	registerScriptObserver(self, self.refreshTrainData, ARMY_NUM_CHANGE)
end

function ProductionSoldierView:onExit()
	self.m_willNum = -1
	self:unschedule()
	self:StopPlayShortInfo()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "LuckdayActivityEffectNotify")
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_UPDATE_ARMY_DATA)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_CITY_RESOURCES_UPDATE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, MSG_QUICK_TROOPS_HARVEST)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "arcButtonClick_ON")
	CCSafeNotificationCenter:unregisterScriptObserver(self,"train.soldier.immediately")
	CCSafeNotificationCenter:unregisterScriptObserver(self,"train.fort.immediately")
	CCSafeNotificationCenter:unregisterScriptObserver(self,"useMultySpeed_Fort")
	CCSafeNotificationCenter:unregisterScriptObserver(self,"useMultySpeed_Soldier")
	unregisterScriptObserver(self, "ProductionSoldierView:setFortSetting")
    unregisterScriptObserver(self, "CCCommonUtils::createBlurSprite")
	unregisterScriptObserver(self, ARMY_NUM_CHANGE)
	self:immediatelyHarvestFinish()
end

function ProductionSoldierView:sendCommandCB( ref )
	local tbl = dictToLuaTable(ref)
	if nil ~= tbl and tbl.multySpeedType then
		local multySpeedType = tbl.multySpeedType
		if tonumber(multySpeedType) == 1 then
            local tempGoodsStr = "";
            if tbl.tempGoodsStr then
                tempGoodsStr = tbl.tempGoodsStr
            end
			if self.m_isFort then
				local cmd = require("game.productionSoldier.FortStartUseGoldCommand").create(self.m_sendArmyId,self.m_sendNum,1, tonumber(multySpeedType), tempGoodsStr)
				cmd:send()
				if CCCommonUtilsForLua:isFunOpenByKey("fun_trap_6_show") and self.isSpecialTrap then
					self:minusCntProduction(MAKE_TRAP_STATUS_ID, self.m_sendNum)
				end
			else
				local cmd = Drequire("game.productionSoldier.TrainSoldierImmediatelyCmd").create(self.m_sendArmyId,self.m_sendNum, 1, tonumber(multySpeedType), tempGoodsStr)
				cmd:send()
				self:minusCntProduction("9600", self.m_sendNum)
			end
		else
			if not self.m_isFort then
				local cmd = require("game.productionSoldier.TrainSoldierCmd").create(self.m_sendArmyId,self.m_sendNum,false)
				
				cmd:send()
				self:minusCntProduction("9600", self.m_sendNum)
			else
				local cmd = require("game.productionSoldier.FortStartCommand").create(self.m_sendArmyId,self.m_sendNum,false)
				cmd:send()
				if CCCommonUtilsForLua:isFunOpenByKey("fun_trap_6_show") and self.isSpecialTrap then
					self:minusCntProduction(MAKE_TRAP_STATUS_ID, self.m_sendNum)
				end

			end
			SoundController:call("playEffects", Music_Sfx_city_train)
			PopupViewController:call("getInstance"):call("removeAllPopupView")
		end
	end
end

function ProductionSoldierView:onReduceClick()
	local trainMax = self:getTrainMax()
	local num = math.floor(self.m_slider:getValue()* trainMax + 0.5)
	num = num - 1
	num = math.max(1, num)

	local percent = (num / trainMax) + 0.00000001
	self.m_slider:setValue(percent)
end

function ProductionSoldierView:onAddClick()
	local trainMax = self:getTrainMax()
	-- local num = math.floor(self.m_slider:call("getValueForLua")* trainMax)
	local num = math.floor(self.m_slider:getValue()* trainMax + 0.5)
	num = num + 1
	num = math.min(num,trainMax)
	if trainMax <= 0 then
		self.m_slider:setValue(1)
	else
		local percent = num/trainMax
		self.m_slider:setValue(percent)
	end
end


function ProductionSoldierView:onUseAddEftClick()
	 
	local armyInfo = self:getCurArmy()

	local armyId = armyInfo:getProperty("armyId")

	if self:isGlory6(armyId) then 
		self:onUseAddEftClickP6()
	else 
		 self:onUseAddEftClickNoP6()
	end 
end 

function ProductionSoldierView:onUseAddEftClickP6()
	local isNightArmy = Glory6Manager.isNightArmy(self.m_armyId)
    local type = USE_TOOL_PRODUCTSOLDIEREFT2
    if isNightArmy then
        type = USE_TOOL_PRODUCTSOLDIEREFT_NIGHT
    elseif self.isAngleArmy then
        type = USE_TOOL_PRODUCTSOLDIEREFT_ANGEL
    end

	if self:isHaveAnyAddEftTool() then
		local dict = CCDictionary:create()
        dict:setObject(CCString:create(type), "type")
        dict:setObject(CCString:create("4249201"), "title")        
        local view = Drequire("game.CommonPopup.UseToolView"):create(type, dict, "4249201")
        PopupViewController:addPopupInView(view)
    elseif nil ~= self.addEftItemId then
    	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:call("addPopupView", ItemGetMethodView:create(self.addEftItemId))
	end
end 
function ProductionSoldierView:onUseAddEftClickNoP6()
    dump(CCCommonUtilsForLua:isFunOpenByKey("fun_trap_6_show"),"onUseAddEftClick----")
    if self.m_isFort and  CCCommonUtilsForLua:isFunOpenByKey("fun_trap_6_show") then
    		-- local dict = CCDictionary:create()
        --    dict:setObject(CCString:create(USE_TOOL_MAKE_TRAP_EFFECT), "type")
        --    dict:setObject(CCString:create("4249201"), "title")
        local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_MAKE_TRAP_EFFECT, dict, "9700550")
        PopupViewController:addPopupInView(view)
    	return
    end

	if self:isHaveAnyAddEftTool() or CCCommonUtilsForLua:isFunOpenByKey("soilders_additon_upper_limit") then
		local dict = CCDictionary:create()
        dict:setObject(CCString:create(USE_TOOL_PRODUCTSOLDIEREFT1), "type")
        dict:setObject(CCString:create("4249201"), "title")
        local view = Drequire("game.CommonPopup.UseToolView"):create(USE_TOOL_PRODUCTSOLDIEREFT1, dict, "4249201")
        PopupViewController:addPopupInView(view)
    elseif nil ~= self.addEftItemId then
    	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:call("addPopupView", ItemGetMethodView:create(self.addEftItemId))
        
    end
end

function ProductionSoldierView:isHaveAnyAddEftTool()
	local armyInfo = self:getCurArmy()

	local armyId = armyInfo:getProperty("armyId")

	if self:isGlory6(armyId) then 
		return  self:isHaveAnyAddEftToolP6()
	else 
		return self:isHaveAnyAddEftToolNoP6()
	end 
end 
function ProductionSoldierView:isHaveAnyAddEftToolP6()
	local res = false
	local m_xmlEftToolIds = CCCommonUtilsForLua:getGroupByKey("control") --读取单次造兵加成道具的id{}

	if nil ~= m_xmlEftToolIds then
        local isNightArmy = Glory6Manager.isNightArmy(self.m_armyId)
        local toolIds = m_xmlEftToolIds["30435111"].k2
        if isNightArmy then
            toolIds = m_xmlEftToolIds["30435111"].k5
        elseif self.isAngleArmy then
            toolIds = m_xmlEftToolIds["30435111"].k6
        end
		toolIds = string.split(toolIds or "", ";")
		if #toolIds > 0 then
			self.addEftItemId = toolIds[1]
		end
		for k,v in pairs(toolIds or {}) do
			local info = ToolController:call("getToolInfoByIdForLua", tonumber(v))
			if info and (info:call("getCNT") > 0) then
				res = true
				break
			end
		end
	end
	return res
end 
function ProductionSoldierView:isHaveAnyAddEftToolNoP6()
	local res = false
	local m_xmlEftToolIds = CCCommonUtilsForLua:getGroupByKey("control") --读取单次造兵加成道具的id{}

	if nil ~= m_xmlEftToolIds then
		local toolIds = m_xmlEftToolIds["30435111"].k1
		toolIds = string.split(toolIds,";")
		if #toolIds > 0 then
			self.addEftItemId = toolIds[1]
		end
		for k,v in pairs(toolIds or {}) do
			local info = ToolController:call("getToolInfoByIdForLua", tonumber(v))
			if info and (info:call("getCNT") > 0) then
				res = true
				break
			end
		end
	end
	return res
end

function ProductionSoldierView:onImmediateBtnClick()
	ButtonSmoker:forwardFunction(self, "onImmediateBtnClick")

	if GlobalData:call("shared"):getProperty("serverType") == 11 then
		CCCommonUtilsForLua:call("flyHint","","",getLang(""))
		return
	end

	if self.haveClick then
		return
	end

	local buttonName = self.m_btnTitle1:getString()
	local content = getLang("4249164", buttonName)
	local func = cc.CallFunc:create(function()
		self.m_waitInterface = GameController:call("getInstance"):call("showWaitInterface1",self.m_immediateBtn)
		self:train(1)

	end)
	local gold = self.mv_tmpGold
	local tipsTag = "ProductionSoldierView_onImmediateBtnClick"
	local primeGold = self.mv_tmpMGold
	YesNoDialog:call("showButtonAndGoldExtra", content, func, buttonName, gold, "", tipsTag, primeGold)
end

function ProductionSoldierView:onTrainBtnClick()
	ButtonSmoker:forwardFunction(self, "onTrainBtnClick")
	if GlobalData:call("shared"):getProperty("serverType") == 11 then
		CCCommonUtilsForLua:call("flyHint","","","")
		return
	end

	if self.m_guideKey ~= "" and self.v_taskArmyId == nil then --假造兵
		local m_info = self:getCurArmy()
		local qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType",math.floor(self.m_buildingId/1000))
		local qid = QueueController:call("getInstance"):call("canMakeItemByType",qType,0)
		if qid~= QID_MAX then
			local curTime = GlobalData:call("getWorldTime")
   			local queueInfos = GlobalData:call("shared"):getProperty("allQueuesInfo")
    		queueInfos[qid]:setProperty("finishTime",curTime+2)
    		queueInfos[qid]:setProperty("startTime",curTime)
    		queueInfos[qid]:setProperty("key",m_info:getProperty("armyId").."00")
    		CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create("SO_train"))
    		CCSafeNotificationCenter:postNotification(MSG_QUICK_TROOPS, CCString:create(string.format("%d;%d",self.m_buildingId,0)))
		end
		PopupViewController:call("getInstance"):call("removeAllPopupView")
		return
	end
	if self.haveClick then
		return
	end

	if (not self:checkEmptyQuene()) then
		local function callback() self:gotoCDPanel() end
		local callfunc = cc.CallFunc:create(callback)
		local dialog = YesNoDialog:call("show", getLang("102106"), callfunc, 0)
		dialog:call("setYesButtonTitle", getLang("101507"))
		return
	end

	if (self.m_notEnoughRes) then
		local trainMax = self:getTrainMax()
		local num = math.floor(self.m_slider:getValue() * trainMax + 0.5)
		if (num > trainMax) then num = trainMax end

		local armyInfo = self:getCurArmy()

		local mix_numType = armyInfo:getProperty("mix_numtype")
		local armyCtl = ArmyController:call("getInstance")
		local salesNum = self:getCurSalesNum(mix_numType, num)

		local serverType = GlobalData:call("shared"):getProperty("serverType")
		if serverType == ServerType.SERVER_BATTLE_FIELD then
			local armyNum = require("game.army.ArmyController"):getArmyNumByMix(tostring(mix_numType))
			salesNum = armyCtl:call("getSalesNum4Ancient", tonumber(mix_numtype), armyNum, num)
		end
         
		local pro2 = {1,1,1,1}
		if not self.m_isFort then
			pro2 = trainSoldierController:getTrainResEffectForARM_11(self.m_armyId)
		end
		
		local woodNum = armyInfo:getProperty("wood") * salesNum * self.m_pro * pro2[1]
		local foodNum = armyInfo:getProperty("food") * salesNum * self.m_pro * pro2[2]
		local silverNum = armyInfo:getProperty("silver") * salesNum * self.m_pro 
		local stoneNum = armyInfo:getProperty("stone") * salesNum * self.m_pro * pro2[3]
		local ironNum = armyInfo:getProperty("iron") * salesNum * self.m_pro * pro2[4]

		
			local luckyreduce = CCCommonUtilsForLua:call("getEffectValueByNum",LUCKDAY_EFFECT_3_VALUE)/100
			if luckyreduce > 0 then
				woodNum = woodNum * (1-luckyreduce)
				foodNum = foodNum * (1-luckyreduce)
				silverNum = silverNum * (1-luckyreduce)
				stoneNum = stoneNum * (1-luckyreduce)
				ironNum = ironNum * (1-luckyreduce)
			end
		


		local needWood = 0
		local needFood = 0
		local needSilver = 0
		local needStone = 0
		local needIron = 0
		local useGold = 0

		local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
		local totalWood = resourceInfo:call("totalWood")
		local totalStone = resourceInfo:call("totalStone")
		local totalIron = resourceInfo:call("totalIron")
		local totalFood = resourceInfo:call("totalFood")

		if (woodNum > totalWood) then
			needWood = woodNum - totalWood
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Wood, needWood)
		end

		if (stoneNum > totalStone) then
			needStone = stoneNum - totalStone
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Stone, needStone)
		end

		if (ironNum > totalIron) then
			needIron = ironNum - totalIron
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Iron, needIron)
		end

		if (foodNum > totalFood) then
			needFood = foodNum - totalFood
			useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Food, needFood)
		end

		local function confirm() self:train(TRAIN_WITH_TIME) end
        local handler = self:registerHandler(confirm) 
	  	local view = ConfirmDialogView:call("createForLua", needFood, needWood, needIron, needStone, needSilver, useGold, handler)
        PopupViewController:call("addPopupView", view)
	else
		self:train(TRAIN_WITH_TIME)
	end

end

function ProductionSoldierView:onUpgradeButtonClick()
	if CCCommonUtilsForLua:call("isFunOpenByKey", "army_upgrade") then
		local view = Drequire("game.armyUpgrade.armyUpgradeView"):create(self.m_armyId, self.m_buildingLevel, self.m_openArms)
		PopupViewController:addPopupInView(view)
	end
end

function ProductionSoldierView:onInfoBtnClick()
	self:cilckInfoBtn()
	ButtonSmoker:forwardFunction(self, "onInfoBtnClick")
end

function ProductionSoldierView:onFortHelpClick()
    local view = TipsView:call("create", getLang("102466"), 0)
    PopupViewController:addPopupView(view)
end

function ProductionSoldierView:onClearCDClick()
	if (self.m_tmpGold > 0) then
		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local gold = playerInfo:getProperty("gold")
		if (gold < self.m_tmpGold) then
			YesNoDialog:call("gotoPayTips")
			return
		end
	end

	QueueController:call("startCCDQueue", self.m_qid, "", false, self.m_tmpGold, "", 2)
	PopupViewController:call("removeAllPopupView")
end

function ProductionSoldierView:onClickRestraint(  )
	-- 兵种克制
	local view = Drequire('game.productionSoldier.RestraintView'):create()
	PopupViewController:addPopupView(view)
end

function ProductionSoldierView:getGuideNode(key)
	if key ~= "" then
		self.m_guideKey = key
		self.v_taskArmyId = nil
		self.v_taskArmyCount = nil
		
		self:resetResNeedNode()
		self:refresh()
		-- 更新数量
		if self.v_taskArmyCount then
			local trainMax = self:getTrainMax()
			local num = math.min(self.v_taskArmyCount,trainMax)
			if trainMax <= 0 then
				self.m_slider:setValue(1)
			else
				self.m_slider:setValue(num/trainMax)
			end
		end

		local function callBack()
            self:guideFunc()
        end
		
        return self.m_trainBtn
	end
end

function ProductionSoldierView:guideFunc()
	self:onTrainBtnClick(nil,cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
end

function ProductionSoldierView:arcButtonClick(pObj)
	local index = pObj:objectForKey("index"):getCString()
	local currentIndex = tonumber(index)+1
	if #self.m_armyIds >= currentIndex then
		self.m_armyId = self.m_armyIds[currentIndex]
	end
	SoundController:call("playEffects", Music_Sfx_click_button)
	self:resetResNeedNode()
	self:refresh()
end

function ProductionSoldierView:cilckInfoBtn()
	local armyInfo = self:getCurArmy()
	if armyInfo == nil then return end
	local dict = CCDictionary:create()
	dict:setObject(armyInfo, "ArmyInfo")
	dict:setObject(CCString:create(tostring(self.m_buildingId)), "buildId")

	--获取一个倒置的armyIds 别问为什么要这样 因为接口需要这样
	local armyIds = {}
	for i = #self.m_armyIds, 1, -1 do
		armyIds[#armyIds + 1] = self.m_armyIds[i]
	end

	local lua_path = "game.soldier.SoldierInfoView"
    package.loaded[lua_path] = nil
    require(lua_path)
    local buildId = armyInfo:call("getBuildId")
    local view
    if math.floor(self.m_buildingId/1000) == FUN_BUILD_FORT then 
    	view = SoldierInfoView:create(armyInfo,self.m_buildingId)
    else
    	view = SoldierMoreInfoView:create(armyInfo,self.m_buildingId,armyIds)
    end
    
    PopupViewController:call("getInstance"):call("addPopupView",view)
end

function ProductionSoldierView:moveSlider()
	if self.m_invalideSlider then
		self.m_invalideSlider = false
		return
	end
	local armyInfo = self:getCurArmy()
	if armyInfo == nil then return end
	local percent = self.m_slider:getValue()
	local trainMax = self:getTrainMax()
	-- 改成 四舍五入，以减少 百分比 和 绝对值 转换过程中的精度损失
	local num = math.floor(percent * trainMax + 0.5)
	if (num <= 0 and trainMax <= 0) then
		num =  1
		self.m_invalideSlider = true
		self.m_slider:setValue(1)
	elseif (num < 1 and trainMax > 0) then
		self.m_invalideSlider = true
		local value = 1.0 / trainMax
		self.m_slider:setValue(value)
		num = 1
	end
	self:refreshTrainNumText(num) 
end

function ProductionSoldierView:editBoxReturn()
	local key = false
	--self.m_arcScroll:call("setBscroll",key)
	local numStr = self.m_useEditTxt:getText()
	local num = 1
	if (numStr ~= "") then
		num = string.gsub(numStr, ",", "")
		num = atoi(num)
	end
	
	local trainMax = self:getTrainMax()
	num = math.max(1, num)
	num = math.min(num, trainMax)

	local percent = num / trainMax
	self.m_slider:setValue(percent)
end

function ProductionSoldierView:editBoxTextChanged()

end

function ProductionSoldierView:update(dt)
	if (self.m_qid == QID_MAX) then return end
	local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
	local qInfo = allQueuesInfo[self.m_qid]
	local curTime = GlobalData:call("shared"):call("getWorldTime")
	local startTime = qInfo:getProperty("startTime")
	if (startTime == 0) then qInfo:setProperty("startTime", curTime) end

	local finishTime = qInfo:getProperty("finishTime")
	local sumTime = finishTime - startTime
	local tcurTime = finishTime - curTime
	local totalTime = qInfo:getProperty("totalTime")--bug fix:进度条和主城界面看到的进度条应该保持一致
	tcurTime = math.max(0, tcurTime)
	sumTime = math.max(1, sumTime)

	if (finishTime <= 0) then
		tcurTime = 0
		sumTime = 1
	end

	local _qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", math.floor(self.m_buildingId / 1000))
	self.m_tmpGold = CCCommonUtilsForLua:call("getGoldByTime", tcurTime, _qType)
	self.m_cdGoldTxt:setString(CC_ITOA(self.m_tmpGold))

	local pro = tcurTime/totalTime
	pro = pro > 1 and 1 or pro
	self.m_timeText:setString(CC_SECTOA(tcurTime))

	local totalW = 342
	local w = (1-pro) * totalW
	local height = self.m_progrossBar:getContentSize().height
	self.m_barClipNode:setContentSize(cc.size(w, height))

	if (tcurTime <= 0) then
		self.m_qid = QID_MAX
		self.m_cdBarNode:setVisible(false)
		self.m_bottomNode:setVisible(true)

		if self.m_armyId and self.m_armyId ~= "" then  
			local approve = CCCommonUtilsForLua:call("getPropById",self.m_armyId,"approve")
	
			if approve and approve ~= ""  and self.m_bottomNode:isVisible() then 
				self.m_bottomNode:setVisible(false)
			end 
		end 
		
		self.m_resNode:setVisible(true)
		self.m_resNeedNode:setVisible(true)
		PopupViewController:call("removeAllPopupView")		
	end	
end

function ProductionSoldierView:setSoldierIdAndNum(armyId,num)
	
	self.m_willArmyId = armyId

	if num < 0 then --默认为最大值
		-- body
		num = self:getTrainMax()
	end
	self.m_willNum = math.min(num,self:getTrainMax())
	self:updateSoldierIdAndNum(self.m_willArmyId,self.m_willNum)
end

function ProductionSoldierView:onTouchBegan(x, y)
	self.m_bSoldiersInTouch = true
	return true
end

function ProductionSoldierView:onTouchMoved(x,y)
	-- body
end

function ProductionSoldierView:onTouchEnded(x,y)
	self.m_bSoldiersInTouch = false
end

function ProductionSoldierView:isFortInfoAllowShow()
	return self.m_isFort and CCCommonUtilsForLua:call("isFunOpenByKey", "fun_trap_6")
end

function ProductionSoldierView:refresh(param)
	local m_info = self:getCurArmy()
	self.m_nodeFortInfo:setVisible(self:isFortInfoAllowShow())
	self.m_soldierIconNode:removeAllChildren()
	self.m_particleNode:removeAllChildren()
	self.m_nodeShortInfo:setVisible(false)
	if m_info == nil then
		self.m_makeResNode:setVisible(false)
		self.m_bottomNode:setVisible(false)
		self.m_numValueTxt:setString("0")
		return
	end

	-- 显示当前兵种图标
	local armType = CCCommonUtilsForLua:call("getPropByIdGroup","arms",self.m_armyId,"arm")
	local armPic = string.format("Icon_army_type%s.png", armType)
	local _iconFrame =  CCLoadSprite:call("getSF", armPic)
	if _iconFrame then
		self.m_armyTypeIcon:setVisible(true)
		self.m_armyTypeIcon:setSpriteFrame(_iconFrame)
	end

	self:refreshTrapDetailInfo()

	--凡是有m_info的话，就更新右上角信息
	if not self.m_isFort then
		self.m_nodeShortInfo:setVisible(true)
		self:UpdatePlayShortAniTick()

		self.m_tipsNode0:setVisible(true)

		local realItemId = m_info:call("getRealItemId")
		local description2 = CCCommonUtilsForLua:call("getPropById", realItemId, "description2")
		local tipStr = getLang(description2)

		local label = CCLabelIF:call("create1", tipStr)
		label:call("setFontSize", 20)
		local size = label:call("getContentSize")
		local scaleX = label:call("getOriginScaleX")

		if (size.width * scaleX > 400) then
		 	local arr = CCArray:create()
		 	arr:addObject(CCString:create(tipStr))

		 	local rollText = RollingText:call("createForLua", arr, 400, 186, 155, 123)
		 	self.m_tipsNode:removeAllChildren()
		 	self.m_tipsNode:setPositionX(-200)
		 	self.m_tipsNode:addChild(tolua.cast(rollText, "cc.Node"))
	 	else
		 	label:call("setColor", cc.c3b(186, 155, 123))
		 	self.m_tipsNode:removeAllChildren()
		 	self.m_tipsNode:setPositionX(0)
		 	self.m_tipsNode:addChild(tolua.cast(label, "cc.Node"))
	 	end

	else
		self:getFortCount()
		self.m_tipsNode0:setVisible(false)
	end
	self:setSoliderIsLock()

	if self.m_soldierLock then
		self.m_makeResNode:setVisible(false)
		self.m_resNeedNode:setVisible(false)
	 	self.m_bottomNode:setVisible(false)
	 	self.m_numValueTxt:setString("0")
	 	self:addSoldierIcon()
	 	self.m_lockTxt:setVisible(true)
	 	self.m_sliderNode:setVisible(false)
	 	return
	end

	self:addSoldierIcon()
	if self.m_isFort then
		local particleName = "WeaponsFire_Wood"
		for i=2,6 do
			local get_particle_name =string.format("%s_%d",particleName,i)
			local particle = ParticleController:call("createParticle",get_particle_name)
			self.m_particleNode:addChild(particle)
		end
	end

	self.m_makeResNode:setVisible(true)
	self.m_bottomNode:setVisible(true)
	self.m_sliderNode:setVisible(true)
	self.m_resNeedNode:setVisible(true)
	self.m_lockTxt:setString("")
    self.curSelectBuildingNum  = self.curSelectBuildingNum or 0
	if m_info:getProperty("isArmy") then
		if (self.m_slider:getValue()>1 or param == nil) and (self.m_willNum == -1) then
			self.m_slider:setValue(self.curSelectBuildingNum / self.m_trainMaxSoldierNum)
		end
		
	else
		if param == nil then
			--默认值改为上次玩家使用金币建造的数量位置，若玩家上次没有使用金币建造，则默认为当前资源可建造陷阱数量
			local trainNum = 1
			local lastGoldBuyCount = self:getLastGoldBuyCount(0) --上次玩家使用金币建造的数量
			
			if lastGoldBuyCount > 0 then
				trainNum = math.min(lastGoldBuyCount,self:getTrainMax())

			else
				trainNum = math.min(self:getFortResourceTrainMax(),self:getTrainMax())	
			end

			local value = 1.0
			if (self:getTrainMax()>=0) then
				value = trainNum*1.0/self:getTrainMax()
			end
			self.m_slider:setValue(value)
		
		elseif self.m_slider:getValue() >1 then
			self.m_slider:setValue(1)
		end
	end

	--以下代码可以注释
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")
	-- local toolInfo = ToolController:call("getToolInfoByIdForLua", 211508) --精铁总数量
	-- local total_fine_iron = toolInfo:call("getCNT")

	self.m_woodTxt:setString(CC_ITOA_K(totalWood))
	self.m_stoneTxt:setString(CC_ITOA_K(totalStone))
	self.m_ironTxt:setString(CC_ITOA_K(totalIron))
	self.m_foodTxt:setString(CC_ITOA_K(totalFood))

	if (math.floor(self.m_buildingId/1000) == FUN_BUILD_FORT) then
		local total = 0
		local fortList = GlobalData:call("shared"):getProperty("fortList")
		for k,v in ipairs4ScatteredT(fortList) do 
			total = total + tonumber(v:getProperty("free"))
		end
		--local str = getLang("102143")..total..self:getMaxFort()
		self.m_fortLimitTxt:setString(getLang("102143",total,self:getMaxFort()))
		self.m_fortLimitTxt:setVisible(true)

	else
		self.m_fortLimitTxt:setVisible(false)
	end

	self.m_numValueTxt:setString(CC_CMDITOAL(m_info:getProperty("free") + m_info:getProperty("march")))

	if self.m_qid ~= QID_MAX then
		self.m_cdBarNode:setVisible(true)
        self.m_bottomNode:setVisible(false)
        self.m_resNode:setVisible(false)
        self.m_resNeedNode:setVisible(false)
	end

	-- 士兵升级
	if not self.m_isFort and CCCommonUtilsForLua:call("isFunOpenByKey", "army_upgrade") and self:canShowArmyUpgrade() then
		self.node_upgrade:setVisible(true)
		self.txt_armyUpgrade:setString(getLang("160036"))
		self.node_upgrade:setPositionY(self.m_nodeDetail:getPositionY() - 50)
	else
		-- 士兵升级
		self.node_upgrade:setVisible(false)
	end
     
    
    if self.m_armyId and self.m_armyId ~= "" then  
		local approve = CCCommonUtilsForLua:call("getPropById",self.m_armyId,"approve")

		if approve and approve ~= ""  and self.m_bottomNode:isVisible() then 
			self.m_bottomNode:setVisible(false)
		end 
	end 
end

function ProductionSoldierView:refreshResource()
	local m_data = CCDictionary:create()
 	m_data:retain()
	self:refresh(m_data)
	m_data:release()
end

function ProductionSoldierView:refreshOneTrainNumText(resType, needResNum,curResNum,txt,luckyReduceValue)
	local isEnough = true
	local tmpResNum = needResNum
	local useGold = 0
	if luckyReduceValue > 0 then
		tmpResNum = needResNum * (1 - luckyReduceValue)
	end


	if tmpResNum > curResNum then
		txt:setColor(cc.c3b(255, 0, 0))
		self.m_notEnoughRes = true
		isEnough = false		
		if resType >= 0 then
			useGold = CCCommonUtilsForLua:call("getResGlodByType", resType, tmpResNum - curResNum)
		end
	else
		txt:setColor(cc.c3b(254,251,0))
	end

	if luckyReduceValue>0 then
		txt:setString(CC_ITOA_K(needResNum))
		---CActivityPopupUIManager:call("setLabelReduce", txt, 2, CC_ITOA_K(tmpResNum), isEnough)
		CActivityPopupUIManager:call("setLabelReduce", txt, 0)

	else
		txt:setString(CC_ITOA_K(needResNum))
		CActivityPopupUIManager:call("setLabelReduce", txt, 0)
	end
	return useGold
end
function ProductionSoldierView:refreshTrainNumText(num)
	local armyInfo = self:getCurArmy()

	local armyId = armyInfo:getProperty("armyId")
    
	if self:isGlory6(armyId) then 
		self:refreshTrainNumTextP6(num,self:isAngleArmy(armyId))
	else 
		self:refreshTrainNumTextNoP6(num,armyInfo,armyId)
	end 
	self:refreshOrignalTime(num)
end 

function ProductionSoldierView:setDefCity(isAngleArmy)	
	if isAngleArmy then
		self.m_nodeGuard:setVisible(true)
		self.m_labelGuard:setString(getLang("9700205"))	--9700205=设置守城
		local move1 = cc.MoveBy:create(0.5, ccp(0, 20))
		local move2 = cc.MoveBy:create(0.5, ccp(0, -20))
		local sequence = cc.Sequence:create(move1, move2)
		local action = cc.RepeatForever:create(sequence)
		self.m_spr14Arrow:stopAllActions()
		self.m_spr14Arrow:runAction(action)

		if self.angelCtrl:isLuckyAngelOpen() then
			self.m_nodeDetail:setPositionY(-218)
			self.m_makeResNode:setPositionY(0)

			self.m_sales1Label:setString(getLang("175834"))
			self.m_sales2Label:setString("100%")
		end
	else
		self.m_nodeGuard:setVisible(false)
	end 
end 
function ProductionSoldierView:refreshTrainNumTextNoP6(num,armyInfo,armyId)	
	

	local mix_numType = armyInfo:getProperty("mix_numtype")

	local armyCtl = ArmyController:call("getInstance")
	local salesNum = self:getCurSalesNum(mix_numType, num)

	self.buildInfo = FunBuildController:call("getFunbuildForLua", self.m_buildingId)
	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_BATTLE_FIELD then
		local armyNum = require("game.army.ArmyController"):getArmyNumByMix(tostring(mix_numType))
		salesNum = armyCtl:call("getSalesNum4Ancient", tonumber(mix_numType), armyNum, num)
	end
	local factionDonateNum = self:getFactionDonateNum(mix_numType)
	if self.m_makeResNode:isVisible() then
		if self.m_curLimitArmyNum == nil then self.m_curLimitArmyNum = 0 end
		if factionDonateNum > 0 then
			local labTxt = string.join('',CC_ITOA_K(self.m_curLimitArmyNum + num - factionDonateNum), '+', CC_ITOA_K(factionDonateNum))
			self.m_curLimitLabel:setString(labTxt)
		else
			self.m_curLimitLabel:setString(CC_ITOA_K(self.m_curLimitArmyNum+num))
		end
	else
		if factionDonateNum > 0 then
			local labTxt = string.join('',CC_ITOA_K(self.m_curLimitArmyNum - factionDonateNum), '+', CC_ITOA_K(factionDonateNum))
			self.m_curLimitLabel:setString(labTxt)
		else
			self.m_curLimitLabel:setString(CC_ITOA_K(self.m_curLimitArmyNum))
		end
	end

	local salesInfo = math.round(armyCtl:call("getMaxSalsValue")*10)
	self.m_sales3Label:setString(salesInfo.."%")

	if self.m_maxLimitArmyNum == nil then self.m_maxLimitArmyNum = 0 end
	if self.m_maxLimitArmyNum > 0 then
		local barPro = math.min((self.m_curLimitArmyNum+num)*1.0/self.m_maxLimitArmyNum, 1)
		self.m_pSalesBar:setScaleX(barPro)
		if armyCtl:call("getMaxSalsValue") <= 1 then
			self.m_pSalesBar:setColor(cc.c3b(0,255,0))
		elseif armyCtl:call("getMaxSalsValue") >2 then
			self.m_pSalesBar:setColor(cc.c3b(255,0,0))
		else
			self.m_pSalesBar:setColor(cc.c3b(255,255,0)) --ccYellow
		end
	end
     
	local m_pro2 = {1,1,1,1}
	if not self.m_isFort then
		m_pro2 = trainSoldierController:getTrainResEffectForARM_11(self.m_armyId)
	end
	--如果打折，更新折扣后的数据
	local woodNum = armyInfo:getProperty("wood") * salesNum * self.m_pro * m_pro2[1]
	local foodNum = armyInfo:getProperty("food") * salesNum * self.m_pro * m_pro2[2]
	local stoneNum = armyInfo:getProperty("stone") * salesNum * self.m_pro * m_pro2[3]
	local ironNum = armyInfo:getProperty("iron") * salesNum * self.m_pro * m_pro2[4]
	
	--local itemNum = math.ceil(armyInfo:getProperty("fine_iron") * num / 100)

	self.m_notEnoughRes = false

	local useGold = 0
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")
	
	--精铁
	-- local toolInfo = ToolController:call("getToolInfoByIdForLua", 211508)
	-- local total_fine_iron = toolInfo:call("getCNT")

	self.luckyReduce =  CCCommonUtilsForLua:call("getEffectValueByNum",LUCKDAY_EFFECT_3_VALUE)/100
	useGold = useGold + self:refreshOneTrainNumText(WorldResourceType.Wood, woodNum, totalWood, self.m_useWoodTxt, self.luckyReduce)
	useGold = useGold + self:refreshOneTrainNumText(WorldResourceType.Stone, stoneNum, totalStone, self.m_useStoneTxt, self.luckyReduce)
	useGold = useGold + self:refreshOneTrainNumText(WorldResourceType.Iron, ironNum, totalIron, self.m_useIronTxt, self.luckyReduce)
	useGold = useGold + self:refreshOneTrainNumText(WorldResourceType.Food, foodNum, totalFood, self.m_useFoodTxt, self.luckyReduce)
	--self:refreshOneTrainNumText(-1, itemNum, total_fine_iron, self.m_useItemTxt, 0)
	self.m_resNeedMap = {}
	self.m_resNeedMap[WorldResourceType.Wood] = woodNum
	self.m_resNeedMap[WorldResourceType.Stone] = stoneNum
	self.m_resNeedMap[WorldResourceType.Iron] = ironNum
	self.m_resNeedMap[WorldResourceType.Food] = foodNum

	local tmpNeedItem = ArmyController:call("getInstance"):call("getTrainNeedItemForLua",salesNum,armyInfo)

	local temp = dictToLuaTable(tmpNeedItem) --要修改的话请注意
	for k,v in pairs(temp or {}) do
		self.m_resNeedMap[tonumber(k)] = math.ceil(tonumber(v))
	end

	     
 --	if isAngleArmy then
	    local items = CCCommonUtilsForLua:call("getPropByIdGroup","arms", self.m_armyId, "items")
		local itemConfig = string.split(items, ";")
		if #itemConfig >= 2 then
			local itemId = atoi(itemConfig[1])
			local tInfo = ToolController:call("getToolInfoByIdForLua", itemId)
			local tIcon = CCLoadSprite:call("getSF", string.format("%s.png", tInfo:getProperty("icon")))
			if tIcon then
				self.m_sprItem2:setSpriteFrame(tIcon)
				CCCommonUtilsForLua:call('setSpriteMaxSize', self.m_sprItem2, 38) 
			end
			local tCount = tInfo:call("getCNT")
			itemNum = atoi(itemConfig[2]) * num
			self:refreshOneTrainNumTextP6(-1, itemNum, tCount, self.m_useItem2Txt, 0)
			self.m_resNeedMap[itemId] = itemNum
		else
			self:refreshOneTrainNumTextP6(-1, 0, 0, self.m_useItem2Txt, 0)
		end
	--end

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	for k,v in pairs(self.m_resNeedMap) do
		local resTotal = 0
		if k==WorldResourceType.Wood then
			resTotal = resourceInfo:call("totalWood")
		elseif k==WorldResourceType.Stone then
			resTotal = resourceInfo:call("totalStone")
		elseif k==WorldResourceType.Iron then
			resTotal = resourceInfo:call("totalIron")
		elseif k==WorldResourceType.Food then
			resTotal = resourceInfo:call("totalFood")
		else
			resTotal = ToolController:call("getToolInfoByIdForLua", k):call("getCNT")
		end

		local c_num = self.m_resNeedMap[k]
		local c_luckyReduce = self.luckyReduce
		if tonumber(k) == WorldResourceType.FineIron then -- 幸运日作用号跟精铁作用号互斥
			c_luckyReduce = 0
		end

		if self.m_resCellMap ==nil then self.m_resCellMap ={} end
		if self.m_resCellMap[k] ==nil then
			local cellNode = ProductionResCellForLua.new():create(k, true)
			cellNode:setData(c_num,resTotal,c_luckyReduce)
			self.m_resCellMap[k] = cellNode
		else
			self.m_resCellMap[k]:setData(c_num,resTotal,c_luckyReduce)
		end
		
        if self.m_soldierViewOptimize and self.m_resCellMap[k] then
            self.m_resCellMap[k]:setVisible(c_num > 0)
        end
	end

    if self.m_soldierViewOptimize then
        self:updateResPosition()
    end

	local num_s = tostring(math.floor(num))

	self.m_useEditTxt:setText(num_s)

	local time = self:getTrainTime(num)*(salesNum / num)

	local timeStr = format_time(time)
	self.m_timeTxt:setString(timeStr)

	local free = armyInfo:getProperty("free")
	local march = armyInfo:getProperty("march")

	self.m_numValueTxt:setString(CC_CMDITOAL(free + march))
	local qType = 0
	if not self.m_isFort then
		local buildType = math.floor(self.m_buildingId / 1000)
		qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", buildType)
	end

	local _tmpGold = CCCommonUtilsForLua:call("getGoldByTime", time, qType) + useGold
	local _tmpMGold = CCCommonUtilsForLua:call("getMGoldByTime",time)
	self.mv_tmpGold = _tmpGold
	self.mv_tmpMGold = _tmpMGold

	if (CCCommonUtilsForLua:call("isFunOpenByKey", "gold_less")~=nil) and(_tmpGold < _tmpMGold)then
		local txtSize = self.m_btnUseGoldTxt:getContentSize()
		local scalex = self.m_btnUseGoldTxt:getScaleX()
		local offx = txtSize.width * scalex / 2
		self.m_goldIcon:setPositionX(self.m_goldIconPosX - offx)
		self.m_btnUseGoldTxt:setPositionX(self.m_goldNumPosX - offx)
		self.m_luckySprite:setVisible(true)
		self.m_goldLessLabel:setVisible(true)
		self.m_btnUseGoldTxt:setString(CC_ITOA(_tmpMGold))

		local scaleX = (self.m_btnUseGoldTxt:getContentSize().width+6)/(self.m_luckySprite:getContentSize().width)
		self.m_luckySprite:setScaleX(scaleX)
		self.m_luckySprite:setPositionX(self.m_btnUseGoldTxt:getPositionX()-3)
		self.m_luckySprite:setPositionY(self.m_btnUseGoldTxt:getPositionY()-3)
		self.m_goldLessLabel:setString(CC_ITOA(_tmpGold))
	else
		self.m_goldIcon:setPositionX(self.m_goldIconPosX)
		self.m_btnUseGoldTxt:setPositionX(self.m_goldNumPosX)
		self.m_btnUseGoldTxt:setString(CC_ITOA(_tmpGold))
		self.m_luckySprite:setVisible(false)
		self.m_goldLessLabel:setVisible(false)
	end

	local flag = true
	if self.m_isFort then
		local total =0
		local fortList = GlobalData:call("shared"):getProperty("fortList")
		for k,v in pairs(fortList) do
			total = total + v:getProperty("free")
		end
		if total >= self:getMaxFort() then
			flag = false
		end
	end

	self.m_newIcon:setVisible(false)
	local unlockLevel = armyInfo:getProperty("unlockLevel")
	if (self.m_buildingLevel >= unlockLevel) then
		local newKey = CCUserDefault:sharedUserDefault():getStringForKey(armyId, "")
		if (newKey == 1) then
			self.m_newIcon:setVisible(true)
		else
			--【Awen】祷告礼堂可强化红点
			if CCCommonUtilsForLua:isFunOpenByKey("11_p6_arms") then
				Dprint("ProductionSoldierView:armyId ", armyId, Glory6Manager.checkIsUnLock(armyId), self.buildInfo:getProperty("starNum"))
				if Glory6Manager.checkIsUnLock(armyId) == false and self.buildInfo and Glory6Manager.armyData then
					local _star = tonumber(self.buildInfo:getProperty("starNum")) or 0
					if _star >= 6 then
						local _skillList = string.split(CCCommonUtilsForLua:call("getPropByIdGroup","arms",armyId,"new_skill"), ';')
						local _ownedItem = getToolCount(211509)	--211509:骑士纹章
						if _ownedItem > 0 then
							for i,v in ipairs(_skillList) do
								if Glory6Manager.armyData[v] and Glory6Manager.getStrenType(Glory6Manager.armyData[v].nowSkillId) ~= StrenType.TopMax then
									local _cost = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","p6_arms",v,"item")) or 0
									_cost = _cost + Glory6Manager.getTodayStrenCount() * Glory6Manager.strenAddK2
									if _ownedItem >= _cost then
										self.m_newIcon:setVisible(true)
										break
									end
								end
							end
						end
					end
				end
			end
		end
	end


	local trainMax = self:getTrainMax()
	if (trainMax > 0 and self.m_buildingLevel >= unlockLevel and flag) then
		self.m_immediateBtn:setEnabled(true)
		self.m_trainBtn:setEnabled(true)
	else
		self.m_immediateBtn:setEnabled(false)
		self.m_trainBtn:setEnabled(false)
	end
    
	if not self.m_isFort or CCCommonUtilsForLua:isFunOpenByKey("fun_trap_6_show") then
		
		local cnt = self:getCntProduction("9600")
		self.m_getAddEftToolBtn:setVisible(true)
		local addY = 30
		if CCCommonUtilsForLua:call("isIosAndroidPad")then
    		addY = 60
    	end

    	local effectTxt = "123511"
    	local useEffectTip = "4249200"
       if  self.m_isFort and CCCommonUtilsForLua:isFunOpenByKey("fun_trap_6_show") then

             self.m_effTxt:setString("")
             self.m_useAddEftTip:setString("")
			 local effectName = CCCommonUtilsForLua:call("getPropByIdGroup", "arms", tostring(armyId), "effect_name")
			  self.m_getAddEftToolBtn:setVisible(effectName ~= "")
			  if effectName == "" then return end
              cnt = self:getCntProduction(MAKE_TRAP_STATUS_ID)            
              effectTxt =  "9700543"
              useEffectTip = "9700544"
		end
        dump(cnt,"refreshTrainNumText------00000")
      
		if cnt>0 then
			self.ext_add_cnt = cnt
			self.m_effTxt:setString(getLang(effectTxt,CC_ITOA(cnt)))

			local p_width = (self.m_effTxt:getContentSize().width)/2+addY
			local width_max = (cc.Director:getInstance():getIFWinSize().width)/2 - 30

			if p_width >= width_max then
				p_width = width_max
			end
			self.m_getAddEftToolBtn:setPositionX(p_width)
			self.m_useAddEftTip:setString("")
		else
			self.m_effTxt:setString("")
			self.m_useAddEftTip:setString(getLang(useEffectTip))
			local p_width = (self.m_useAddEftTip:getContentSize().width)/2+addY
			local width_max = (cc.Director:getInstance():getIFWinSize().width)/2 - 30

			if p_width >= width_max then
				p_width = width_max
			end
			self.m_getAddEftToolBtn:setPositionX(p_width)
			if self.ext_add_cnt > 0 then
				self.ext_add_cnt = 0
				self.m_trainMaxBase = 0
				self:makeTrainMaxSoldierNum()
				self:refreshLuckyDayState(nil)
			end
		end
		
	end 	
	
end

function ProductionSoldierView:train(trainType)
	if not trainType then trainType = 0 end

	local armyInfo = self:getCurArmy()
	if (not self:checkEmptyQuene() and trainType == 0) then
		local function callback() self:gotoCDPanel() end
		local callfunc = cc.CallFunc:create(callback)
		local dialog = YesNoDialog:call("show", getLang("102106"), callfunc, 0)
		dialog:call("setYesButtonTitle", getLang("101507"))
		return
	end

	local armyId = armyInfo:getProperty("armyId")
	if (armyId == "") then return end

	local trainMax = self:getTrainMax()
	local num = math.floor(self.m_slider:getValue() * trainMax + 0.5)
	if (num <= 0) then num = 1 end
	if (num > trainMax) then num = trainMax end

	local pro2 = {1,1,1,1}
	if not self.m_isFort then
		pro2 = trainSoldierController:getTrainResEffectForARM_11(self.m_armyId)
	end

	local mix_numType = armyInfo:getProperty("mix_numtype")
	local armyCtl = ArmyController:call("getInstance")
	local salesNum = self:getCurSalesNum(mix_numType, num)

	local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_BATTLE_FIELD then
		local armyNum = require("game.army.ArmyController"):getArmyNumByMix(tostring(mix_numType))
		salesNum = armyCtl:call("getSalesNum4Ancient", tonumber(mix_numType), armyNum, num)
	end

	local woodNum = armyInfo:getProperty("wood") * salesNum * self.m_pro * pro2[1]
	local foodNum = armyInfo:getProperty("food") * salesNum * self.m_pro * pro2[2]
	local silverNum = armyInfo:getProperty("silver") * salesNum * self.m_pro
	local stoneNum = armyInfo:getProperty("stone") * salesNum * self.m_pro * pro2[3]
	local ironNum = armyInfo:getProperty("iron") * salesNum * self.m_pro * pro2[4]

	
	local luckyReduce = CCCommonUtilsForLua:call("getEffectValueByNum", 453) / 100
	woodNum = woodNum * (1 - luckyReduce)
	foodNum = foodNum * (1 - luckyReduce)
	stoneNum = stoneNum * (1 - luckyReduce)
	ironNum = ironNum * (1 - luckyReduce)	
	

	local needWood = 0
	local needFood = 0
	local needSilver = 0
	local needStone = 0
	local needIron = 0
	local useGold = 0

	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")

	if (woodNum > totalWood) then
		needWood = woodNum - totalWood
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Wood, needWood)
	end

	if (stoneNum > totalStone) then
		needStone = stoneNum - totalStone
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Stone, needStone)
	end

	if (ironNum > totalIron) then
		needIron = ironNum - totalIron
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Iron, needIron)
	end

	if (foodNum > totalFood) then
		needFood = foodNum - totalFood
		useGold = useGold + CCCommonUtilsForLua:call("getResGlodByType", WorldResourceType.Food, needFood)
	end

	if trainType == 2 then
		self:maxInstantCallBack()
		return
	end
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local time = self:getTrainTime(num)*(salesNum/num)

	if (self.m_buildingId > 1000) then
		local uid = playerInfo:getProperty("uid")
		local key = uid.."_"..CC_ITOA(math.floor(self.m_buildingId / 1000))
		CCUserDefault:sharedUserDefault():setStringForKey(key, armyId)
		CCUserDefault:sharedUserDefault():flush()
	end

	if (trainType == TRAIN_WITH_TIME) then
		local gold = playerInfo:getProperty("gold")
		if (gold < useGold and useGold > 0) then
			YesNoDialog:call("showYesDialog", getLang("E100001"))
			return
		end

		self.haveClick = true
		self.m_isWaitingSeverRes = true
		trainSoldierController:setHospitleNeedResMap(self.m_resNeedMap)

		-- 加速道具 批量使用
		if CCCommonUtilsForLua:isFunOpenByKey("accelerate_optimize") then
			if canMultyGoodsContainTime(5, time) then
				self.m_trainSoldier = num
				self.m_sendArmyId = armyId
				self.m_sendNum = num
				local multySpeedType = 5
				if self.m_isFort then
					multySpeedType = 4
				end

				local speedController = require("game.controller.MultySpeedController").getInstance()
				if not speedController:useMultSpeedImmediately(multySpeedType, time) then  --没有立即使用加速道具时，弹加速弹窗
				    local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(tostring(multySpeedType), tostring(time))
					PopupViewController:addPopupView(view)
				end

				local uid = PlayerInfoController:getUid()
				local recordKey = string.join("prevTrainTotal", uid, tostring(armyId))
				CCUserDefault:sharedUserDefault():setIntegerForKey(recordKey, num)
				CCUserDefault:sharedUserDefault():flush()
				self.curSelectBuildingNum = num

				return
			end
		else
			if isUseMultySpeedOpen(5, time) then
				self.m_trainSoldier = num
				self.m_sendArmyId = armyId
				self.m_sendNum = num
				local multySpeedType = 5
				if self.m_isFort then
					multySpeedType = 4
				end

				local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(tostring(multySpeedType), tostring(time))
				PopupViewController:addPopupView(view)
				
				local uid = PlayerInfoController:getUid()
				CCUserDefault:sharedUserDefault():setIntegerForKey(recordKey, num)
				CCUserDefault:sharedUserDefault():flush()
				self.curSelectBuildingNum = num

				return
			end
		end

		

		if armyInfo:getProperty("isArmy") then
			local cmd = require("game.productionSoldier.TrainSoldierCmd").create(armyId, num, useGold > 0 and true or false)
			
			cmd:send()
			self:minusCntProduction("9600", num)
		else
			local cmd = require("game.productionSoldier.FortStartCommand").create(armyId, num, useGold > 0 and true or false)
			cmd:send()
			
			if CCCommonUtilsForLua:isFunOpenByKey("fun_trap_6_show") and  self.isSpecialTrap then
					self:minusCntProduction(MAKE_TRAP_STATUS_ID, num)
			end

		end
		SoundController:call("playEffects", Music_Sfx_city_train)
		PopupViewController:call("getInstance"):call("removeAllPopupView")

	else --type =1 
		self.m_immediateBtn:setEnabled(false)
		local _qType = 0
		if not self.m_isFort then
			_qType = CCCommonUtilsForLua:call("getQueueTypeByBuildType", math.floor(self.m_buildingId / 1000))
		end	
		local gold = CCCommonUtilsForLua:call("getGoldByTime", time, _qType) + useGold
		if (CCCommonUtilsForLua:call("isEnoughResourceByType", WorldResourceType.Gold, gold)) then
			local tmpStr = self.m_useEditTxt:getText()
			local num = atoi(string.gsub(tmpStr, ",", ""))
			self:writeLastGoldBuyCount(num) --把用金币购买的数量写入userdefault
			self.m_trainSoldier = num
			trainSoldierController:setHospitleNeedResMap(self.m_resNeedMap)
			if armyInfo:getProperty("isArmy") then
				dump("TrainSoldierImmediatelyCmd-----0000")
				local cmd = Drequire("game.productionSoldier.TrainSoldierImmediatelyCmd").create(armyId, num, 1, 0)
				self:minusCntProduction("9600", num)
				cmd:send()
			else
				dump("TrainSoldierImmediatelyCmd-----1111")
				local cmd = require("game.productionSoldier.FortStartUseGoldCommand").create(armyId,num,1,0)
				cmd:send()
				if CCCommonUtilsForLua:isFunOpenByKey("fun_trap_6_show") and  self.isSpecialTrap then
					self:minusCntProduction(MAKE_TRAP_STATUS_ID, num)
				end
			end

			
			SoundController:call("playEffects", Music_Sfx_city_train)
			self.haveClick = true
		else
			YesNoDialog:call("gotoPayTips")
		end

	end
	local uid = PlayerInfoController:getUid()
	local recordKey = string.join("prevTrainTotal", uid, tostring(armyId))
	CCUserDefault:sharedUserDefault():setIntegerForKey(recordKey, num)
	CCUserDefault:sharedUserDefault():flush()
	self.curSelectBuildingNum = num
end

function ProductionSoldierView:checkEmptyQuene()
	local allQueuesInfo = GlobalData:call("shared"):getProperty("allQueuesInfo")
	local btype = math.floor(self.m_buildingId/1000)
	local qtype = 0
	if btype == FUN_BUILD_BARRACK1 then
		qtype = TYPE_FORCE
	elseif btype == FUN_BUILD_BARRACK2 then
		qtype = TYPE_RIDE_SOLDIER
	elseif btype == FUN_BUILD_BARRACK3 then
		qtype = TYPE_BOW_SOLDIER
	elseif btype == FUN_BUILD_BARRACK4 then
		qtype = TYPE_CAR_SOLDIER
	elseif btype == FUN_BUILD_FORT then
		qtype = TYPE_FORT
	else
		qtype = TYPE_FORCE
	end

	local flag = true
	local qInfo = allQueuesInfo[qtype]
	if qInfo then
		local curTime = qInfo:call("getTime")
		local finishTime = qInfo:getProperty("finishTime")
		if (finishTime > curTime) then
			flag = false
		end
	end

	return flag
end

function ProductionSoldierView:gotoCDPanel(type)
	if self.m_isShowRefresh then return end
	self.m_isWaitingSeverRes = false
	self.haveClick = false
	self:removeWaitInterface()
	local curTime = GlobalData:call("shared"):call("getWorldTime")
	local btype = math.floor(slef.m_buildingId/1000)
	local m_info = self:getCurArmy()
	local armyId = m_info:getProperty("armyId")
	if btype == FUN_BUILD_FORT then
		local fortList = GlobalData:call("shared"):getProperty("fortList")
		local info = fortList[tostring(armyId)]
		info:setProperty("train",self.m_trainSoldier)
	else
		local armyList = GlobalData:call("shared"):getProperty("armyList")
		local info = armyList[tostring(armyId)]
		info:setProperty("train",self.m_trainSoldier)
	end

	CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create("SO_train"))
	PopupViewController:call("goBackPopupView")
	CCSafeNotificationCenter:postNotification(MSG_QUICK_TROOPS, CCString:create(string.format("%d;%d",self.m_buildingId,0)))
end

function ProductionSoldierView:maxInstantCallBack()
	local m_info = self:getCurArmy()
	local armyId = m_info:getProperty("armyId")
	if armyId =="" then return end

	local num = self:getTrainMax()
	trainSoldierController:setHospitleNeedResMap(self.m_resNeedMap)

	if m_info:getProperty("isArmy") then
		local cmd = require("game.productionSoldier.TrainSoldierImmediatelyCmd").create(armyId, num, 1, 0)
		cmd:send()
	else
		local cmd = require("game.productionSoldier.FortStartUseGoldCommand").create(armyId,num,1,0)
		cmd:send()
	end
	PopupViewController:call("goBackPopupView")
end

-- function ProductionSoldierView:instantCallBack()
-- 	local m_info = self:getCurArmy()
-- 	local tmpStr = self.m_useEditTxt:getText()
	
-- end

function ProductionSoldierView:getMaxFort()
	local total = 0
	local imperialInfo = GlobalData:call("shared"):getProperty("imperialInfo")
	for k,v in pairs (imperialInfo) do
		if math.floor(k/1000) == FUN_BUILD_WALL then
			total = total + v:getProperty("para1")
		end
	end
	return total + math.floor(CCCommonUtilsForLua:call("getEffectValueByNum",88))
end

function ProductionSoldierView:addSoldierIcon()
	local btype= math.floor(self.m_buildingId/1000)
	local pos = ccp(0,172)

	if btype == FUN_BUILD_FORT then
		pos = ccp(0,50)
	elseif btype==FUN_BUILD_BARRACK4 then
		pos = ccp(0,120)
	end

	local m_info = self:getCurArmy()
	local icon = tostring(m_info:call("getBodyIcon"))
	local pic = CCLoadSprite:call("createSprite",icon)

	if self.m_isFort then
		pic:setScale(1.5)
	else
		pic:setScale(1)
		if icon=="ico107212.png" then
			pic:setScale(0.8)
		end
		 CCCommonUtilsForLua:setSpriteMaxSize(pic, 650)
	end
	pic:setPosition(pos)
	self.m_soldierIconNode:addChild(pic)

	if self.m_soldierLock then
		CCCommonUtilsForLua:call("setSpriteGray",pic,true)
	end

	if btype == FUN_BUILD_BARRACK4 then
		pic:setScale(0.85)
		self.m_soldierBg:setVisible(false)
	else
		self.m_soldierBg:setVisible(true)
	end

end

function ProductionSoldierView:confirmCallBack()
	train(0)
end

function ProductionSoldierView:immediatelyFinishHandle(pObj)
	CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create("SO_train"))
	self:removeWaitInterface()
	self.haveClick = false
	self.m_immediateBtn:setEnabled(true)
	--兵移动到训练场的动画
	if math.floor(self.m_buildingId/1000) ~= FUN_BUILD_FORT then
		ImperialScene:call("onPlayMoveTroops", self.m_buildingId)
	end

	local m_info = self:getCurArmy()
	local armyId = m_info:getProperty("armyId")

	local armyList = GlobalData:call("shared"):getProperty("armyList")
	local info = armyList[tostring(armyId)]
	--fix 梯度造兵 跨梯度一键加速操作无效 bug
	-- info:setProperty("train",self.m_trainSoldier)

	CCSafeNotificationCenter:postNotification(MSG_QUICK_TROOPS, CCString:create(string.format("%d;%d",self.m_buildingId,1)))

	--if m_info:getProperty("mix_numtype") >0 and ArmyController:call('getInstance'):
	local mix_numtype = m_info:getProperty("mix_numtype")
	local curLimitArmyNumMap = ArmyController:call("getInstance"):call("getLimitMapForLua","curLimitArmyNumMap")
	local mix_numtype = m_info:getProperty("mix_numtype")
	if (mix_numtype>0 and curLimitArmyNumMap ~= nil) then
		ArmyController:call("getInstance"):call("makeRefreshLimitArmy")
		curLimitArmyNumMap = dictToLuaTable(curLimitArmyNumMap)
		local serverType = GlobalData:call("shared"):getProperty("serverType")
		if serverType == ServerType.SERVER_BATTLE_FIELD then
			self.m_curLimitArmyNum = require("game.army.ArmyController"):getArmyNumByMix(tostring(mix_numtype))
		else
			self.m_curLimitArmyNum = tonumber(curLimitArmyNumMap[tostring(mix_numtype)])
		end
		
		self:refreshLuckyDayState(nil)
	end
end

function ProductionSoldierView:immediatelyHarvestFinish(pObj)
	if self.m_waitInterface ~= nil then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
end

function ProductionSoldierView:immediatelyFinishFortHandle(pObj)
	CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create("SO_train"))
	self.haveClick = false
	self.m_immediateBtn:setEnabled(true)
	local m_info = self:getCurArmy()

	if math.floor(self.m_buildingId/1000) == FUN_BUILD_FORT then
		local armyId = m_info:getProperty("armyId")
		local fortList = GlobalData:call("shared"):getProperty("fortList")
		local item = fortList[tostring(armyId)]
		if item then
			item:setProperty("train",self.m_trainSoldier)
		end
	end

	CCSafeNotificationCenter:postNotification(MSG_QUICK_TROOPS, CCString:create(string.format("%d;%d",self.m_buildingId,1)))
	local curLimitArmyNumMap = ArmyController:call("getInstance"):call("getLimitMapForLua","curLimitArmyNumMap")
	local mix_numtype = m_info:getProperty("mix_numtype")
	if (mix_numtype>0 and curLimitArmyNumMap ~= nil) then
		ArmyController:call("getInstance"):call("makeRefreshLimitArmy")
		curLimitArmyNumMap = dictToLuaTable(curLimitArmyNumMap)
		if serverType == ServerType.SERVER_BATTLE_FIELD then
			self.m_curLimitArmyNum = require("game.army.ArmyController"):getArmyNumByMix(tostring(mix_numtype))
		else
			self.m_curLimitArmyNum = tonumber(curLimitArmyNumMap[tostring(mix_numtype)])
		end
		self:refreshLuckyDayState(nil)
	end
	self:refreshTrainNumText(self.m_trainSoldier)
end

function ProductionSoldierView:AsyLoadRes(type)
	if not self.m_nodeBlack == nil then
		return
	end
	self.m_nodeBlack = cc.Node:create()
	local node  = self.m_nodeBlack
	node:setPosition(-38,350)
	self.m_soldierNode:addChild(node,-10)

	local pic1 = CCLoadSprite:call("createSprite","black.png")
	pic1:setAnchorPoint(ccp(1,0.5))
	pic1:setOpacity(0)
	node:addChild(pic1)
	pic1:runAction(cc.FadeIn:create(0.1))

	local pic2 = CCLoadSprite:call("createSprite","black.png")
	pic2:setAnchorPoint(ccp(0,0.5))
	pic2:setFlipX(true)
	pic2:setOpacity(0)
	node:addChild(pic2)
	pic2:runAction(cc.FadeIn:create(0.1))

	local pic3 = CCLoadSprite:call("createSprite","black.png")
	pic3:setAnchorPoint(ccp(1.0,0))
	pic3:setPosition(0,-412)
	pic3:setFlipY(true)
	pic3:setOpacity(0)
	node:addChild(pic3)
	pic3:runAction(cc.FadeIn:create(0.1))

	local pic4 = CCLoadSprite:call("createSprite","black.png")
	pic4:setAnchorPoint(ccp(0,0))
	pic4:setPosition(0,-412)
	pic4:setFlipY(true)
	pic4:setFlipX(true)
	pic4:setOpacity(0)
	node:addChild(pic4)
	pic4:runAction(cc.FadeIn:create(0.1))

	self.m_soldierBg:setVisible(math.floor(self.m_buildingId/1000) ~= FUN_BUILD_BARRACK4)

end

function ProductionSoldierView:getFortResourceTrainMax()
	local m_info = self:getCurArmy()
	local resourceSupport = 2^32
	function getMax(max,totalResource,resourcePerNum)
		if resourcePerNum <= 0 then
			return max
		end
		local num = math.floor(totalResource/resourcePerNum)
		if max > num then 
			return num
		else
			return max
		end
	end
	local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
	local totalWood = resourceInfo:call("totalWood")
	local totalStone = resourceInfo:call("totalStone")
	local totalIron = resourceInfo:call("totalIron")
	local totalFood = resourceInfo:call("totalFood")
	resourceSupport = getMax(resourceSupport,totalFood,m_info:getProperty("food"))
	resourceSupport = getMax(resourceSupport,totalWood,m_info:getProperty("wood"))
	resourceSupport = getMax(resourceSupport,totalIron,m_info:getProperty("iron"))
	resourceSupport = getMax(resourceSupport,totalStone,m_info:getProperty("stone"))

	return resourceSupport

end

function ProductionSoldierView:getFortRecommandCount()
	local m_info = self:getCurArmy()
	local time = m_info:getProperty("time")

	local total = 0
	local imperialInfos = GlobalData:call("shared"):getProperty("imperialInfo")
	for buildId, buildInfo in pairs(imperialInfos) do
		if (math.floor(buildId / 1000) == FUN_BUILD_FORT) then
			total = total + buildInfo:getProperty("para2")
		end
	end
	local effect = FORT_PRODUCT_SPEED_EFFECT
	local buildInfoEnd = imperialInfos[#imperialInfos]:getProperty("uuid")
	local num = 14400*(1.0 + CCCommonUtilsForLua:call("getEffectValueByNum",effect,true,buildInfoEnd)/100.0) * (1.0+total/100)/time
	return num

end

function ProductionSoldierView:getFortCountByHour(hourCount)
	local m_info = self:getCurArmy()
	local time = m_info:getProperty("time")
	local buildingUuid = ""
	local total = 0
	local buildingUuid = ""
	local effect = FORCE_PRODUCT_SPEED_EFFECT
	local imperialInfo = GlobalData:call("shared"):getProperty("imperialInfo")
	for k,v in pairs (imperialInfo) do
		if math.floor(k/1000) == FUN_BUILD_FORT then
			total = total + v:getProperty("para2")
			buildingUuid = v:getProperty("uuid")
		end
	end

	effect = FORT_PRODUCT_SPEED_EFFECT

	local num = (hourCount*60*60)*((100+CCCommonUtilsForLua:call("getEffectValueByNum",effect,true,buildingUuid))/100)*(1.0+total/100)/time
	
	return num
end

function ProductionSoldierView:writeLastGoldBuyCount(count)
	local m_info = self:getCurArmy()
	if not m_info:getProperty("isArmy") then
		local udKey = "trap_"..self.m_armyId
		CCUserDefault:sharedUserDefault():setIntegerForKey(udKey, count)
		CCUserDefault:sharedUserDefault():flush()
	end	
end

function ProductionSoldierView:getLastGoldBuyCount(count)
	local lastGoldBuyCount = 0
	local m_info = self:getCurArmy()
	if not m_info:getProperty("isArmy") then
		local udKey = "trap_"..self.m_armyId
		lastGoldBuyCount = CCUserDefault:sharedUserDefault():getIntegerForKey(udKey, count)
	end
	return lastGoldBuyCount
end

function ProductionSoldierView:updateSoldierIdAndNum(armyId, num)
	local _aidx = -1
	for i,v in pairs(self.m_armyIds or {}) do
		if armyId == self.m_armyIds[i] then _aidx = i-1 break end
	end
	
	if _aidx >= -1 then
		-- body
		Dprint("@@@_aidx = ",_aidx)
		--self.m_arcScroll:call("setCurrentIndex",_aidx)
		CCSafeNotificationCenter:postNotification("ArcScrollView::setShowPosWithObj", CCInteger:create(_aidx))
	else
		return 
	end

	
	self.m_armyId = armyId
	self.m_begArmyId = armyId
	self:resetResNeedNode()
	self:refresh()

	local value = 1.0
	if self:getTrainMax() > 0 then
		value = num * 1.0 / self:getTrainMax()
	end
	self.m_slider:setValue(value)
	local m_info = self:getCurArmy()

	if m_info == nil then return end

	if num <= 0 and value <= 0 then
		num =1 
		self.m_invalideSlider = true
		self.m_slider:setValue(1)
	elseif num<1 and value>0 then
		self.m_invalideSlider = true
		local value1 = 1.0
		if self:getTrainMax() > 0 then
			value1 = num *1.0/self:getTrainMax()
		end
		self.m_slider:setValue(value1)
		num =1
	end
	self:refreshTrainNumText(num)
	self:setCurBarProgress()
	--self:setSoliderIsLock()
end

function ProductionSoldierView:upStarMode()
	 --注意HD版界面没有m_starIcon
	 self.m_detailInfo:setVisible(false)
	 local starSp = CCLoadSprite:call("createSprite","soldier_star.png")
	 self.m_starIcon:addChild(starSp)
	 self.m_starIcon:setScale(1)
	 self.m_starIcon:setVisible(true)

end

function ProductionSoldierView:getCurArmy()
	if self.m_isFort then
		return GlobalData:call("getArmyFortInfoById", self.m_armyId)			 
	else
		return  GlobalData:call("getArmyInfoById",self.m_armyId)
	end	
end

function ProductionSoldierView:getArmy(armyId)
	if self.m_isFort then
		return GlobalData:call("getArmyFortInfoById", self.m_armyId)
	else
		return GlobalData:call("getArmyInfoById", armyId)
	end		
end

function ProductionSoldierView:setCurBarProgress()
	local armyInfo = self:getCurArmy()
	if armyInfo == nil then return end
	self:setBarProgress(1, armyInfo:getProperty("attack"), self.m_iMaxAttack)
	self:setBarProgress(2, armyInfo:getProperty("defence"), self.m_iMaxDefense)
	self:setBarProgress(3, armyInfo:getProperty("health"), self.m_iMaxHp)
end

function ProductionSoldierView:setAniBarProgress(proType, dt, iBeg, iEnd, iMax)
	local dMax = 0.5
	local fCur = 0.0
	if (dt < dMax) then
		fCur = iBeg + (iEnd - iBeg) * (dt / dMax)
	else
		fCur = iEnd
	end

	self:setBarProgress(proType, fCur, iMax)
end

function ProductionSoldierView:setBarProgress(proType, value, max)
	local size = self.m_nodeProgress:getContentSize()
	max = max == nil and 10 or max
	local pro = value / max
	pro = pro > 1 and 1 or pro
	pro = pro < 0 and 0 or pro
	local iWidth = math.floor(pro * size.width)

	local bar
	local barBack

	if (proType == 1) then
		bar = self.m_clipAttack
		barBack = self.m_barAttackBack
	elseif (proType == 2) then
		bar = self.m_clipDefense
		barBack = self.m_barDefenceBack
	elseif (proType == 3) then
		bar = self.m_clipHP
		barBack = self.m_barHPBack
	end
	local s2 = cc.size(iWidth, size.height)

	--背板缩放绘制
	if (barBack) then
		barBack:setPreferredSize(s2)
	end

	--前景裁剪
	if (bar) then
		s2.width = s2.width - 3
		bar:setContentSize(s2)
	end
end


function ProductionSoldierView:initShortInfo()
	self.m_iMaxAttack = 10
	self.m_iMaxDefense = 10
	self.m_iMaxHp = 10

	for i = 1, #self.m_armyIds do
		local armyId = self.m_armyIds[i]
		local armyInfo = GlobalData:call("getArmyInfoById", armyId)
		
		local attack = armyInfo:getProperty("attack")
		local defense = armyInfo:getProperty("defence")
		local health = armyInfo:getProperty("health")

		if (attack > self.m_iMaxAttack) then self.m_iMaxAttack = attack end
		if (defense > self.m_iMaxDefense) then self.m_iMaxDefense = defense end
		if (health > self.m_iMaxHp) then self.m_iMaxHp = health end
	end

	self.m_barAttackBack:setPosition(self.m_clipAttack:getPosition())
	self.m_barDefenceBack:setPosition(self.m_clipDefense:getPosition())
	self.m_barHPBack:setPosition(self.m_clipHP:getPosition())

	self:setCurBarProgress()
end

function ProductionSoldierView:CheckForPlay()
	self:refreshLuckyDayTxt()
	if (self.m_begArmyId == self.m_armyId) then return end

	--如果玩家拖动的话，就延迟0.5秒播放，防止他想看从1段到10段的差距
    --如果玩家松开的话，那么就立即播放当前的
    local fWait = 0.5
    if (self.m_bSoldiersInTouch) then
    	local d = os.time() - self.m_fAniTick - fWait
    	if d < 0 then return end
    end
    self:StartPlayShortInfo()
end

function ProductionSoldierView:PlayShortInfo()
	local d = WorldController:call("getTime") / 1000 - self.m_fAniTick
	if (d < 0) then
		self:StopPlayShortInfo()
	else
		self:SetAniBarProgressDt(d)
	end	
end

function ProductionSoldierView:SetAniBarProgressDt(dt)
	if self.m_isFort then return end
	local aiBeg = GlobalData:call("getArmyInfoById", self.m_begArmyId)
	local aiEnd = GlobalData:call("getArmyInfoById", self.m_armyId)

	self:setAniBarProgress(1, dt, aiBeg:getProperty("attack"), aiEnd:getProperty("attack"), self.m_iMaxAttack)
	self:setAniBarProgress(2, dt, aiBeg:getProperty("defence"), aiEnd:getProperty("defence"), self.m_iMaxDefense)
	self:setAniBarProgress(3, dt, aiBeg:getProperty("health"), aiEnd:getProperty("health"), self.m_iMaxHp)

end

function ProductionSoldierView:StartPlayShortInfo()
  	if self.m_bPlayAniInfo then return end	
	if self.playEntry then
		unCommonScheduleScriptFunc(self.playEntry)
  		self.playEntry = nil
  	end
  	-- local function updateinfo(dt) self:PlayShortInfo(dt) end
	self.playEntry = commonScheduleScriptFunc(self, self.PlayShortInfo, 0)
  	-- self.playEntry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updateinfo, 0, false)
  	
  	self.m_bPlayAniInfo = true
  	self.m_fAniTick = WorldController:call("getTime") / 1000
end

function ProductionSoldierView:StopPlayShortInfo()
	if self.playEntry then
		unCommonScheduleScriptFunc(self.playEntry)
  		self.playEntry = nil
  	end
  	self.m_bPlayAniInfo = false
  	self.m_begArmyId = self.m_armyId
  	self:setCurBarProgress()
end


function ProductionSoldierView:UpdatePlayShortAniTick()

	self.m_fAniTick = WorldController:call("getInstance"):call("getTime")
end

function ProductionSoldierView:refreshLuckyDayTxt()
	local luckyDay = CLuckdayController:call("getInstance")
	if (luckyDay:call("checkLuckyDayType",3))then
		self.m_luckyDayLabel:setVisible(true)
		self.m_luckyDayLabel:call("setString",luckyDay:call("getLuckyDayEffectDialog"))
	else
		self.m_luckyDayLabel:setVisible(false)
	end
end

function ProductionSoldierView:refreshLuckyDayState(pObj)
	local num = math.floor(self.m_slider:getValue() * self:getTrainMax() + 0.5)
	local maxNum = self:getTrainMax()
    if num == 0 then
        num = 1
	elseif num > maxNum then 
        num = maxNum 
    end
	self:refreshTrainNumText(num)
end

function ProductionSoldierView:setSoliderIsLock()
	self.m_soldierLock = false
	local armyInfo = self:getCurArmy()
	if armyInfo == nil then return end
	local strLockInfo = ""
	local unLockLevel = armyInfo:getProperty("unlockLevel")
	if self.m_buildingLevel < unLockLevel then
		-- 102119=该兵种将在{0}{1}级时解锁！
		strLockInfo = strLockInfo..getLang("102119",getLang(self.m_buildingName),CC_CMDITOAL(unLockLevel))
	end

	local armyId = armyInfo:getProperty("armyId")
	local unlock_science = CCCommonUtilsForLua:getPropByIdGroup("arms",armyId,"unlock_science")
	local unlock_civi_science = CCCommonUtilsForLua:getPropByIdGroup("arms",armyId,"unlock_civi_science")
	self.unlockid = 0
	if unlock_science ~= "" then
		local sciencevec = CCCommonUtilsForLua:splitString(unlock_science,"|")
		for i=1,#sciencevec do
			local scienceCell = {}
			scienceCell = CCCommonUtilsForLua:splitString(sciencevec[i],";")

			if #scienceCell ==2 then
				local st = false
				local scienceId = tonumber(scienceCell[1])
				local value = tonumber(scienceCell[2])
				local tmpName = ""
				local scienceInfo = GlobalData:call("shared"):getProperty("scienceInfo")
				if scienceId ~= nil and value~=nil then
					local getName = scienceInfo:call("getInfoMapNameForLua",scienceId,value)
					if getName ~= "" then
						st = true
						tmpName = getName
					end
				end

				if st then
					if strLockInfo ~= "" then
						strLockInfo = strLockInfo.."\n"
					end
					strLockInfo = strLockInfo..getLang("175803",tostring(tmpName))
					
				end

			end
		end
	end
	self.m_goBtn:setVisible(false)
	if unlock_civi_science ~= "" then 
		local sciencevec = CCCommonUtilsForLua:splitString(unlock_civi_science,"|")
		for i=1,#sciencevec do
			local scienceCell = {}
			scienceCell = CCCommonUtilsForLua:splitString(sciencevec[i],";")
			if #scienceCell ==2 then
				local st = false
				local scienceId = tonumber(scienceCell[1])
				local value = tonumber(scienceCell[2])
				local tmpName = ""
				local scienceInfo = GlobalData:call("shared"):getProperty("scienceInfo")
				
				if scienceId ~= nil and value~=nil then
					local getName = scienceInfo:call("getInfoRaceMapNameForLua",scienceId,value)
					if getName ~= "" then
						st = true
						tmpName = getName
					end
				end
				if st then
					if strLockInfo ~= "" then
						strLockInfo = strLockInfo.."\n"
					end
					strLockInfo = strLockInfo..getLang("175802",tostring(tmpName))
					--前往按钮
					self.m_goBtn:setVisible(true)
					CCCommonUtilsForLua:setButtonTitle(self.m_goBtn, getLang("103658"))     -- 151950=邀请盟友购买
					self.unlockid =  scienceId
				end

			end
		end
	end

	if strLockInfo ~= "" then
		self.m_lockTxt:setString(strLockInfo)
		self.m_soldierLock = true
		
	end
end

function ProductionSoldierView:onGoClick( ref )
	MyPrint("ProductionSoldierView:onGoClick",self.unlockid)
	if self.unlockid == 0 then 
		return 
	end
	-- self:call("closeSelf")
	local dict = CCDictionary:create()
    dict:setObject(CCString:create("ScienceRacePopupView"), "name")
    dict:setObject(CCString:create(self.unlockid), "scienceId")
    LuaController:call("openPopViewInLua", dict)
end

function ProductionSoldierView:onClickBtnGuard()
	require("game.army.angel.AngelArmyController").getInstance():openSettingView(2)
end


function ProductionSoldierView:updateResPosition()
    local armyInfo = self:getCurArmy()
    if armyInfo == nil then
        return 
    end

    local tempTypeVec = {}
    tempTypeVec[#tempTypeVec+1] = WorldResourceType.Wood
    tempTypeVec[#tempTypeVec+1] = WorldResourceType.Food
    tempTypeVec[#tempTypeVec+1] = WorldResourceType.Iron
    tempTypeVec[#tempTypeVec+1] = WorldResourceType.Stone
    

	if  self:isNewArmy(self.m_armyId)  then 
		local items = CCCommonUtilsForLua:call("getPropByIdGroup","arms", self.m_armyId, "items")
		local itemConfig = string.split(items, ";")
		if #itemConfig >= 2 then
			local itemId = atoi(itemConfig[1])
			tempTypeVec[#tempTypeVec+1] = itemId
		end 
	else 
		local getneedItemMap = armyInfo:call("getNeedItemMapForLua")

		local dict = dictToLuaTable(getneedItemMap)
	
		for k,v in pairs(dict or {}) do
			tempTypeVec[#tempTypeVec+1] = tonumber(k)
		end
	end 

    local getneedItemMap = armyInfo:call("getNeedItemMapForLua")
    local dict = dictToLuaTable(getneedItemMap)
    for k,v in pairs(dict or {}) do
        tempTypeVec[#tempTypeVec+1] = tonumber(k)
    end
    
    local realCells = {}
    local cellTypeVec = {}
    for k,v in pairs(tempTypeVec or {}) do
        local cell = self.m_resCellMap[tempTypeVec[k]]
        if cell and cell:isVisible() then
            realCells[tempTypeVec[k]] = cell
            cellTypeVec[#cellTypeVec+1] = tempTypeVec[k]
        end
    end

    local cellNumbers = #cellTypeVec
    if cellNumbers == 0 then
        return
    end

    local cellWidth = math.floor(600/cellNumbers)
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        cellWidth = math.floor(1362/cellNumbers)
    end

    local midIdx = math.floor(cellNumbers/2)
    --奇数个
    if cellNumbers%2 == 1 then
        --hanxiao (cellTypeVec.size()==5 || cellTypeVec.size()==7)
        -- 5种资源，上3下2 上每间隔1.5，下间隔1
        --7种资源，上4下3  上每间隔 1， 下间隔1
        local num = 1
        local key_floor = 1
        local dis_x = -0.6

        if cellNumbers == 5 then
            midIdx = 3
            realCells[cellTypeVec[midIdx]]:setPosition(ccp(0,-10))
            realCells[cellTypeVec[midIdx]]:setVisible(true)
            dis_x = 0
            local j = 1.5
            for i=1,2 do
                if key_floor < 0 then 
                    dis_x = -0.6
                else
                    dis_x = 0
                end
                realCells[cellTypeVec[midIdx-num]]:setPosition(ccp(-j*cellWidth,dis_x*cellWidth-10))
                realCells[cellTypeVec[midIdx+num]]:setPosition(ccp(j*cellWidth,dis_x*cellWidth-10))
                realCells[cellTypeVec[midIdx-num]]:setVisible(true)
                realCells[cellTypeVec[midIdx+num]]:setVisible(true)
                num = num +1
                key_floor = key_floor * -1
                j = j-0.5
            end
        elseif cellNumbers == 7 then
            midIdx = 4
            realCells[cellTypeVec[6]]:setPosition(ccp(0,-0.6*cellWidth))
            realCells[cellTypeVec[6]]:setVisible(true)
            local j = 1
            for i =1,3 do
                if key_floor < 0 then 
                    dis_x = -0.6
                else
                    dis_x = 0
                end
                realCells[cellTypeVec[midIdx-num]]:setPosition(ccp(-j*cellWidth,dis_x*cellWidth))
                realCells[cellTypeVec[midIdx+num]]:setPosition(ccp(j*cellWidth,dis_x*cellWidth))
                realCells[cellTypeVec[midIdx-num]]:setVisible(true)
                realCells[cellTypeVec[midIdx+num]]:setVisible(true)
                num = num +1
                key_floor = key_floor * -1
            end
        else
            midIdx = midIdx + 1
            realCells[cellTypeVec[midIdx]]:setPosition(ccp(0,-20))
            realCells[cellTypeVec[midIdx]]:setVisible(true)
            
            for i=1, midIdx-1 do
                realCells[cellTypeVec[midIdx-i]]:setPosition(ccp(-i*cellWidth,-20))
                realCells[cellTypeVec[midIdx+i]]:setPosition(ccp(i*cellWidth,-20))
                realCells[cellTypeVec[midIdx-i]]:setVisible(true)
                realCells[cellTypeVec[midIdx+i]]:setVisible(true)
            end
        end
    --偶数个
    else
        if cellNumbers < 6 then
            local lidx = midIdx
            local ridx = midIdx+1

            for i=0,midIdx-1 do
                realCells[cellTypeVec[lidx-i]]:setPosition(ccp(-i*cellWidth - cellWidth/2,-20))
                realCells[cellTypeVec[ridx+i]]:setPosition(ccp(i*cellWidth + cellWidth/2,-20))
                realCells[cellTypeVec[lidx-i]]:setVisible(true)
                realCells[cellTypeVec[ridx+i]]:setVisible(true)
            end
		elseif cellNumbers == 6 then

	        local sortArr = {
				2,4,3,1,5,6

			}
			local up_idx = midIdx
    		local down_idx = midIdx+1
    		local dis_x = -0.6
    		local key_floor = -1
			
			local  c,r = 0,0
			local  pox = -cellWidth  * 1.5 - 30
			for i= 1,#sortArr do
				local index = sortArr[i]
				local  w =  (i -1)%3 
				local   h =  math.floor((i -1) /3) 
				realCells[cellTypeVec[index]]:setPosition(ccp(pox + w * cellWidth * 1.8,h*dis_x*cellWidth -10))
    			realCells[cellTypeVec[index]]:setVisible(true)
			end 
        else
            local up_idx = midIdx
            local down_idx = midIdx+1
            local dis_x = -0.6
            local key_floor = -1
            if cellNumbers ~= 6 then key_floor = -1.5 end
            for i=1,midIdx-1 do
                realCells[cellTypeVec[up_idx-i]]:setPosition(ccp(key_floor*cellWidth,0))
                realCells[cellTypeVec[down_idx+i]]:setPosition(ccp(key_floor*cellWidth,dis_x*cellWidth))
                realCells[cellTypeVec[up_idx-i]]:setVisible(true)
                realCells[cellTypeVec[down_idx+i]]:setVisible(true)
                key_floor = key_floor + 1
            end
        end
    end
end

function ProductionSoldierView:resetResNeedNode()
	local armyInfo = self:getCurArmy()
	if armyInfo == nil then
		return 
	end

	local armyId = armyInfo:getProperty("armyId")
	local cellTypeVec = {}
	cellTypeVec[#cellTypeVec+1] = WorldResourceType.Wood
	cellTypeVec[#cellTypeVec+1] = WorldResourceType.Food
	cellTypeVec[#cellTypeVec+1] = WorldResourceType.Iron
	cellTypeVec[#cellTypeVec+1] = WorldResourceType.Stone
    
	self:setDefCity(self:isAngleArmy(armyId))
	if self:isGlory6(armyId) or  self:isNewArmy(armyId)  then 
		cellTypeVec[#cellTypeVec+1] = WorldResourceType.FineIron 

		if self:isAngleArmy(armyId) or  self:isNewArmy(armyId) then 
			local items = CCCommonUtilsForLua:call("getPropByIdGroup","arms", self.m_armyId, "items")
			local itemConfig = string.split(items, ";")
			if #itemConfig >= 2 then
				local itemId = atoi(itemConfig[1])
				cellTypeVec[#cellTypeVec+1] = itemId

			end 
		end  
	else 
		local getneedItemMap = armyInfo:call("getNeedItemMapForLua")

		local dict = dictToLuaTable(getneedItemMap)
	
		for k,v in pairs(dict or {}) do
			cellTypeVec[#cellTypeVec+1] = tonumber(k)
		end
	end 
	

	for k,v in pairs(self.m_resCellMap or {}) do
		if not v then 
			Dprint("")
		end 
		self.m_resNeedNode:addChild(v)
		v:setVisible(false)
	end
	for k,v in pairs(cellTypeVec or {}) do
		if k>4 then
			local cell = ProductionResCellForLua.new():create(cellTypeVec[k], true)
			self.m_resCellMap[cellTypeVec[k]] = cell
			self.m_resNeedNode:addChild(cell) 
		end
	end
	local cellNumbers = #cellTypeVec

	local cellWidth = math.floor(600/cellNumbers)
	if CCCommonUtilsForLua:call("isIosAndroidPad") then
		cellWidth = math.floor(1362/cellNumbers)
	end

	local midIdx = math.floor(cellNumbers/2)
	--奇数个
	if cellNumbers%2 == 1 then
		--hanxiao (cellTypeVec.size()==5 || cellTypeVec.size()==7)
        -- 5种资源，上3下2 上每间隔1.5，下间隔1
        --7种资源，上4下3  上每间隔 1， 下间隔1
        local num = 1
        local key_floor = 1
        local dis_x = -0.6

        if cellNumbers == 5 then
        	midIdx = 3
        	self.m_resCellMap[cellTypeVec[midIdx]]:setPosition(ccp(0,-10))
        	self.m_resCellMap[cellTypeVec[midIdx]]:setVisible(true)
        	dis_x = 0
        	local j = 1.5
        	for i=1,2 do
        		if key_floor < 0 then 
        			dis_x = -0.6
        		else
        			dis_x = 0
        		end
        		self.m_resCellMap[cellTypeVec[midIdx-num]]:setPosition(ccp(-j*cellWidth,dis_x*cellWidth-10))
        		self.m_resCellMap[cellTypeVec[midIdx+num]]:setPosition(ccp(j*cellWidth,dis_x*cellWidth-10))
        		self.m_resCellMap[cellTypeVec[midIdx-num]]:setVisible(true)
        		self.m_resCellMap[cellTypeVec[midIdx+num]]:setVisible(true)
        		num = num +1
        		key_floor = key_floor * -1
        		j = j-0.5
        	end
        elseif cellNumbers == 7 then
        	midIdx = 4
        	self.m_resCellMap[cellTypeVec[6]]:setPosition(ccp(0,-0.6*cellWidth))
        	self.m_resCellMap[cellTypeVec[6]]:setVisible(true)
        	for i =1,3 do
        		if key_floor < 0 then 
        			dis_x = -0.6
        		else
        			dis_x = 0
        		end
        		self.m_resCellMap[cellTypeVec[midIdx-num]]:setPosition(ccp(-j*cellWidth,dis_x*cellWidth))
        		self.m_resCellMap[cellTypeVec[midIdx+num]]:setPosition(ccp(j*cellWidth,dis_x*cellWidth))
        		self.m_resCellMap[cellTypeVec[midIdx-num]]:setVisible(true)
        		self.m_resCellMap[cellTypeVec[midIdx+num]]:setVisible(true)
        		num = num +1
        		key_floor = key_floor * -1
        	end
        else
        	self.m_resCellMap[cellTypeVec[midIdx]]:setPosition(ccp(0,0))
        	self.m_resCellMap[cellTypeVec[midIdx]]:setVisible(true)
        	
        	for i=0,midIdx-1 do
        		self.m_resCellMap[cellTypeVec[midIdx-i]]:setPosition(ccp(-i*cellWidth,0))
        		self.m_resCellMap[cellTypeVec[midIdx+i]]:setPosition(ccp(i*cellWidth,0))
        		self.m_resCellMap[cellTypeVec[midIdx-i]]:setVisible(true)
        		self.m_resCellMap[cellTypeVec[midIdx+i]]:setVisible(true)
        	end
        end
    --偶数个
    else
    	if cellNumbers < 6 then
    		local lidx = midIdx
    		local ridx = midIdx+1

    		for i=0,midIdx-1 do
    			self.m_resCellMap[cellTypeVec[lidx-i]]:setPosition(ccp(-i*cellWidth - cellWidth/2,-20))
    			self.m_resCellMap[cellTypeVec[ridx+i]]:setPosition(ccp(i*cellWidth + cellWidth/2,-20))
    			self.m_resCellMap[cellTypeVec[lidx-i]]:setVisible(true)
    			self.m_resCellMap[cellTypeVec[ridx+i]]:setVisible(true)
    		end
		elseif cellNumbers == 6 then


            
	        local sortArr = {
				2,4,3,1,5,6

			}
			local up_idx = midIdx
    		local down_idx = midIdx+1
    		local dis_x = -0.6
    		local key_floor = -1
			
			local  c,r = 0,0
			local  pox = -cellWidth  * 1.5 - 30
			for i= 1,#sortArr do
				local index = sortArr[i]
				local  w =  (i -1)%3 
				local   h =  math.floor((i -1) /3) 
				self.m_resCellMap[cellTypeVec[index]]:setPosition(ccp(pox + w * cellWidth * 1.8,h*dis_x*cellWidth -10))
    			self.m_resCellMap[cellTypeVec[index]]:setVisible(true)
			end 
    	else
    		local up_idx = midIdx
    		local down_idx = midIdx+1
    		local dis_x = -0.6
    		local key_floor = -1
    		if cellNumbers ~= 6 then key_floor = -1.5 end
    		for i=1,midIdx-1 do
    			self.m_resCellMap[cellTypeVec[up_idx-i]]:setPosition(ccp(key_floor*cellWidth,0))
    			self.m_resCellMap[cellTypeVec[down_idx+i]]:setPosition(ccp(key_floor*cellWidth,dis_x*cellWidth))
    			self.m_resCellMap[cellTypeVec[up_idx-i]]:setVisible(true)
    			self.m_resCellMap[cellTypeVec[down_idx+i]]:setVisible(true)
    			key_floor = key_floor + 1
    		end

    	end

	end

	self.m_curLimitArmyNum =0
	local armyId = armyInfo:getProperty("armyId")
	
	local mix_numtype = armyInfo:getProperty("mix_numtype")

	if (mix_numtype > 0) then
		self.m_resSalesNode:setVisible(true)
		local soldierLimitMap= ArmyController:call("getInstance"):call("getLimitMapForLua","soldierLimitMaxMap")

		soldierLimitMap = dictToLuaTable(soldierLimitMap)
		self.m_maxLimitArmyNum = tonumber(soldierLimitMap[tostring(mix_numtype)])

		if self.m_maxLimitArmyNum > 0 then
			local tmpStr = "/"
			self.m_maxLimitLabel:setString(tmpStr..CC_ITOA_K(self.m_maxLimitArmyNum))
		end
		local curLimitArmyNumMap = ArmyController:call("getInstance"):call("getLimitMapForLua","curLimitArmyNumMap")
		curLimitArmyNumMap = dictToLuaTable(curLimitArmyNumMap)

		local serverType = GlobalData:call("shared"):getProperty("serverType")
		if serverType == ServerType.SERVER_BATTLE_FIELD then
			self.m_curLimitArmyNum = require("game.army.ArmyController"):getArmyNumByMix(tostring(mix_numtype))
		else
			self.m_curLimitArmyNum = tonumber(curLimitArmyNumMap[tostring(mix_numtype)])
		end
    else
    	self.m_resSalesNode:setVisible(false)
	end
	if self.m_pro == nil or self.m_pro == 0 then
		local armyId = armyInfo:getProperty("armyId")
		local arm = CCCommonUtilsForLua:call("getPropById",armyId,"arm")
		local effect = 0
		local armType = atoi(arm)
		if armType == 1 or armType == 2 then
			effect = BU_FEED
		elseif armType == 3 or armType == 4 then
			effect = QI_FEED
		elseif armType == 5 or armType == 6 then
			effect = GONG_FEED
		elseif armType == 7 or armType == 8 then
			effect = CHE_FEED
		end

		local effect_1_7 = 0
		if armyInfo:getProperty("armyLevel") < 7 then
			effect_1_7 = CCCommonUtilsForLua:call("getEffectValueByNum",ARMY_FEED_RESOURCE_1_7)
		end
		local resCostEff = 0

		local getTotalArmy = ArmyController:call("getInstance"):call("getTotalArmy")


		local traink1 = ArmyController:call("getInstance"):call("getTrain_k1")
		
		if not self.m_isFort and getTotalArmy < traink1 then
			resCostEff = CCCommonUtilsForLua:call("getEffectValueByNum",451)
		end
		local productCostBuffEffect = CCCommonUtilsForLua:call("getEffectValueByNum",2151) --王国增益造兵资源消耗减少
		local num_reduce1 = CCCommonUtilsForLua:call("getEffectValueByNum",PRODUCT_TRAIN_RES_EFFECT,true,self.m_buildingUuid)
		local num_reduce2 = CCCommonUtilsForLua:call("getEffectValueByNum",effect,true,self.m_buildingUuid)
		self.m_pro = math.max(1-(effect_1_7+resCostEff+num_reduce1+num_reduce2+productCostBuffEffect)/100,0.001)
		
		self.m_pro2 = {1, 1, 1, 1}
		if not self.m_isFort then
			self.m_pro2 = trainSoldierController:getTrainResEffectForARM_11(armyId)
		end
		
		self.luckyReduce = CCCommonUtilsForLua:call("getEffectValueByNum",LUCKDAY_EFFECT_3_VALUE)/100
		
	end

	self:makeTrainMaxSoldierNum()

end

function ProductionSoldierView:setRecalCulate( armyId )
	self.m_reCalCulate = false
	if nil ~= armyId then
		if nil ~= self.m_curSoldierId and (tonumber(self.m_curSoldierId) == T12_BU_XML_ID or tonumber(self.m_curSoldierId) == T12_QI_XML_ID or tonumber(self.m_curSoldierId) == T12_GONG_XML_ID or tonumber(self.m_curSoldierId) == T12_CHE_XML_ID) then -- 当前是t12等级兵种 需要刷新
			self.m_reCalCulate = true
		elseif tonumber(armyId) == T12_BU_XML_ID or tonumber(armyId) == T12_QI_XML_ID or tonumber(armyId) == T12_GONG_XML_ID or tonumber(armyId) == T12_CHE_XML_ID then -- 下一个切换的是t12兵种 需要刷新
			self.m_reCalCulate = true
		elseif nil == self.m_curSoldierId then -- 第一次进入 需要刷新
			self.m_reCalCulate = true
		elseif self.m_trainMaxBase == 0 then
			self.m_reCalCulate = true
		end 
		self.m_curSoldierId = armyId
	end  
end

function ProductionSoldierView:isReCalculate()
	return self.m_reCalCulate
end

function ProductionSoldierView:makeTrainMaxSoldierNumNoP6(armyInfo,mix_numtype,armyId)

	self:setRecalCulate(armyId)
	if self:isReCalculate() then -- T12兵特殊处理
		self.m_noTrainEffectNum = 0
		local trainTotal = 0
		local armyTotal = 0
		if armyInfo:getProperty("isArmy") then
			local imperialInfos = GlobalData:call("shared"):getProperty("imperialInfo")
			for buildId, buildInfo in pairs(imperialInfos) do
				if (math.floor(buildId / 1000) == FUN_BUILD_BARRACK) then
					trainTotal = trainTotal + buildInfo:getProperty("para1")
				end
			end
			trainTotal = trainTotal + FunBuildController:call("getInstance"):getProperty("building_base_k2")

			local productTotleEffNum = 0
			
			local armType =atoi(CCCommonUtilsForLua:call("getPropById",armyId,"arm"))
			if armType == 1 or armType == 2 then
				productTotleEffNum = SOLDER_BU_MAX_EFF
			elseif armType == 3 or armType == 4 then
				productTotleEffNum = SOLDER_QI_MAX_EFF
			elseif armType == 5 or armType == 6 then
				productTotleEffNum = SOLDER_GONG_MAX_EFF
			elseif armType == 7 or armType == 8 then
				productTotleEffNum = SOLDER_CHE_MAX_EFF
			end
			local extTotalNum = CCCommonUtilsForLua:call("getEffectValueByNum",productTotleEffNum,true,self.m_buildingUuid)

			--t12 造兵数量增加
			local t12TrainNumEffectNum = -1
			if tonumber(armyId) == T12_BU_XML_ID then
				t12TrainNumEffectNum = T12_BU_TRAIN_NUM
			elseif tonumber(armyId) == T12_QI_XML_ID then
				t12TrainNumEffectNum = T12_QI_TRAIN_NUM
			elseif tonumber(armyId) == T12_GONG_XML_ID then
				t12TrainNumEffectNum = T12_GONG_TRAIN_NUM
			elseif tonumber(armyId) == T12_CHE_XML_ID then
				t12TrainNumEffectNum = T12_CHE_TRAIN_NUM
			end
			local t12TrainNumEffect = 0
			if t12TrainNumEffectNum > 0 then
				t12TrainNumEffect = CCCommonUtilsForLua:call("getEffectValueByNum",t12TrainNumEffectNum)
			end
			local trainNumBuffEffect = CCCommonUtilsForLua:call("getEffectValueByNum",2152)       
          

			local num_e1 = CCCommonUtilsForLua:call("getEffectValueByNum",PRODUCT_TRAIN_NUM_EFFECT,true,self.m_buildingUuid)
			local num_e2 = CCCommonUtilsForLua:call("getEffectValueByNum",897,true,self.m_buildingUuid)
            Dprint("最大造兵数量--trainTotal",trainTotal,extTotalNum,num_e1,num_e2,rainNumBuffEffect,t12TrainNumEffect)
		   
			self.m_trainMaxBase = trainTotal + extTotalNum + num_e1 + num_e2 + trainNumBuffEffect + t12TrainNumEffect
			self.m_noTrainEffectNum = self.m_trainMaxBase - num_e1
		
		else
        
			local fortList = GlobalData:call("shared"):getProperty("fortList")
			for k,v in ipairs4ScatteredT(fortList) do 
				armyTotal = armyTotal + tonumber(v:getProperty("free"))
			end
			local tenHourCount = self:getFortCountByHour(10) --10小时可制造陷阱量
			local temp = math.min(tenHourCount,self:getMaxFort() - armyTotal)
			self.m_trainMaxBase = math.max(temp,1)

			 if self.m_isFort and CCCommonUtilsForLua:isFunOpenByKey("fun_trap_6_show") then
			 	local level =  CCCommonUtilsForLua:call("getPropByIdGroup", "arms", tostring(armyId), "level")              
                local  productId = trainSoldierController:getTrapProductionNumber(tonumber(level))
           	    local effect = CCCommonUtilsForLua:call("getEffectValueByNum",productId,true,self.m_buildingUuid)
                self.m_trainMaxBase = self.m_trainMaxBase + effect

                self.m_noTrainEffectNum = self.m_trainMaxBase - effect

			 end
			 -- Dprint("makeTrainMaxSoldierNum---111111",	self.m_trainMaxBase)
		end
	end

    --新手引导只能训练10

	if self.m_guideKey ~= "" and self.v_taskArmyId == nil then
		self.m_trainMaxBase = FunBuildController:call("getInstance"):getProperty("building_base_k2")
    end

	self.m_trainMaxSoldierNum = math.floor(self.m_trainMaxBase)

	--记录上一次训练的数量，如果训练数量大于目前 资源支持的最大值，则取当前的资源所支持的最大值
	local uid = PlayerInfoController:getUid()
	local recordKey = string.join("prevTrainTotal", uid, tostring(armyId))
	local recordMaxNum = CCUserDefault:sharedUserDefault():getIntegerForKey(recordKey, 0)
	self.curSelectBuildingNum = self.m_trainMaxSoldierNum
	if recordMaxNum < self.m_trainMaxSoldierNum and recordMaxNum ~= 0 then
		self.curSelectBuildingNum = recordMaxNum
	end

	if mix_numtype > 0 then
		local canTrainNum = ArmyController:call("getInstance"):call("getMaxTrainNumByMixType",mix_numtype)
		self.m_trainMaxSoldierNum = math.floor(math.min(canTrainNum,self.m_trainMaxSoldierNum))
	end
end 
function ProductionSoldierView:makeTrainMaxSoldierNum()
	  Dprint("makeTrainMaxSoldierNum---")
	--计算造兵最大值
	local armyInfo = self:getCurArmy()
	local mix_numtype = armyInfo:getProperty("mix_numtype")
	--设置是否刷新
	local armyId = armyInfo:getProperty("armyId")
    
	if self:isGlory6(armyId) then 
		self.m_trainMaxSoldierNum = self:getGlory6TrainMax()

		local uid = PlayerInfoController:getUid()
		local recordKey = string.join("prevTrainTotal", uid, tostring(armyId))
		local recordMaxNum = CCUserDefault:sharedUserDefault():getIntegerForKey(recordKey, 0)
		self.curSelectBuildingNum = self.m_trainMaxSoldierNum
		if recordMaxNum < self.m_trainMaxSoldierNum and recordMaxNum ~= 0 then
			self.curSelectBuildingNum = recordMaxNum
		end
	else 
		self:makeTrainMaxSoldierNumNoP6(armyInfo,mix_numtype,armyId)
	end 
   
	
end

function ProductionSoldierView:getFortCount()
	if self.m_guideKey ~= "" then
        self.m_trainMaxBase = FunBuildController:call("getInstance"):getProperty("building_base_k2")
    else
		local fortList = GlobalData:call("shared"):getProperty("fortList")
		local armyTotal = 0
		for k,v in ipairs4ScatteredT(fortList) do 
			armyTotal = armyTotal + tonumber(v:getProperty("free"))
		end
		local tenHourCount = self:getFortCountByHour(10) --10小时可制造陷阱量
		local temp = math.min(tenHourCount,self:getMaxFort() - armyTotal)
		self.m_trainMaxBase = math.max(temp,1)

         if self.m_isFort and CCCommonUtilsForLua:isFunOpenByKey("fun_trap_6_show") then

         	local armyInfo = self:getCurArmy()
         	local armyId = tonumber(armyInfo:getProperty("armyId"))
            local level =  CCCommonUtilsForLua:call("getPropByIdGroup", "arms", tostring(armyId), "level")              
            local  productId = trainSoldierController:getTrapProductionNumber(tonumber(level))
           	local effect = CCCommonUtilsForLua:call("getEffectValueByNum",productId,true,self.m_buildingUuid)
            self.m_trainMaxBase = self.m_trainMaxBase + effect

           	Dprint("makeTrainMaxSoldierNum---444444",armyId,level,productId,effect, self.m_trainMaxBase)
         end	
    end
	self.m_trainMaxSoldierNum = math.floor(self.m_trainMaxBase)

	Dprint("makeTrainMaxSoldierNum---55555",self.m_trainMaxBase)
end

--controllert
function ProductionSoldierView:getCntProduction(group)
	local ret =0 
	ret = ToolController:call("getCntProductionForLua", tostring(group))
	return ret
end

--controller
function ProductionSoldierView:minusCntProduction(group, trainNum)

	if self:isGlory6(self.m_armyId) then
	
		ToolController:call("minusCntProductionForLua",tostring(self:getEffectId()))
	else 
		if trainNum and self.m_noTrainEffectNum > 0 and trainNum < self.m_noTrainEffectNum then
			-- 用于非精准的判断是否消耗训练加成次数
		else
			ToolController:call("minusCntProductionForLua",tostring(group))
		end
	end 

	
end

function ProductionSoldierView:getEffectId()
    local effectId = EFFECT_NUM_P6
    if Glory6Manager.isNightArmy(self.m_armyId) then
        effectId = EFFECT_NUM_NIGHT 
    elseif self.isAngleArmy then
        effectId = EFFECT_NUM_ANGEL 
    end
    return effectId
end

function ProductionSoldierView:schedule()
	-- local function updatefunc1(dt) self:update(dt) end 
	-- self.entry1 = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc1, 1.0, false)
	if self.entry1 then
		unscheduleLuaScriptFunc(self.entry1)
		self.entry1 = nil
	end
	self.entry1 = scheduleLuaScriptFunc(self, self.update)

	if self.entry2 then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry2)
		self.entry2 = nil
	end
	local function updatefunc2(dt) 
		if not tolua.isnull(self) then
			self:CheckForPlay(dt) 
		end
	end 
	self.entry2 = cc.Director:getInstance():getScheduler():scheduleScriptFunc(updatefunc2, 0, false)
end

function ProductionSoldierView:unschedule()
	if self.entry1 then
		--cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry1)
		unscheduleLuaScriptFunc(self.entry1)
		self.entry1 = nil
	end

	if self.entry2 then
		cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry2)
		self.entry2 = nil
	end
end

function ProductionSoldierView:removeWaitInterface()
	if (self.m_waitInterface) then
		self.m_waitInterface:call("remove")
		self.m_waitInterface = nil
	end
end

function ProductionSoldierView:changeFortSetting()
	local cmd = Drequire("game.command.ChangeFortSetting").create(self.m_fortSettingOpen and 0 or 1)
	cmd:send()
end

function ProductionSoldierView:setFortSetting()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	self.m_fortSettingOpen = playerInfo:getProperty("isDuelSkill") == 0
	if self.m_fortSettingOpen then
		CCCommonUtilsForLua:setSpriteGray(self.m_touchBtnBg, false)
		CCCommonUtilsForLua:setSpriteGray(self.m_touchBtn1, false)
		self.m_touchBtn1:setPositionX(29)
		self.m_touchBtn:setPositionX(29)
	else
		CCCommonUtilsForLua:setSpriteGray(self.m_touchBtnBg, true)
		CCCommonUtilsForLua:setSpriteGray(self.m_touchBtn1, true)
		self.m_touchBtn1:setPositionX(-29)
		self.m_touchBtn:setPositionX(-29)
	end
end

function ProductionSoldierView:onClickSetting()
	self.m_fortSettingOpen = not self.m_fortSettingOpen
	if not self.m_fortSettingOpen then
		local function confirm()
			self:changeFortSetting()
		end

		-- 572021=关闭此选项时，在城堡被发起决斗时，所有陷阱不参与战斗，不进行损失，同时在被决斗时也不会提供守城属性
		YesNoDialog:call("showYesNoFun", getLang("572021"), cc.CallFunc:create(confirm), getLang("confirm"), nil, getLang("cancel_btn_label"))
	else
		self:changeFortSetting()
	end
end

function ProductionSoldierView:getFactionDonateNum(mixType)
	local donateData = self.m_factionDonateLvData
	local factionDonateTbl = require("game.NewWorld.FactionController").getInstance():getFactionDonateData()
	if not table.isNilOrEmpty(factionDonateTbl) then
		donateData[mixType] = 0
		for id, count in pairs(factionDonateTbl) do
			local mix_numtype = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "arms", id, "mix_numtype"))
			if mix_numtype == mixType then
				donateData[mixType] = donateData[mixType] + atoi(count)
			end
		end
	end
	return donateData[mixType] or 0
end

function ProductionSoldierView:getCurSalesNum(mix_numType, num)
	local armyCtl = ArmyController:call('getInstance')
	return armyCtl:call("getSalesNum",tonumber(mix_numType),num) 
end

function ProductionSoldierView:refreshTrainData()
	self:makeTrainMaxSoldierNum()
end

function ProductionSoldierView:onGainExplainClick()
	if self.m_isFort then
		timeGainExplainCtrl:showView("5")
		return
	end
	local armyInfo = self:getCurArmy()
	local armyId = armyInfo:getProperty("armyId")
	timeGainExplainCtrl:showView("2", armyId)
end

function ProductionSoldierView:refreshOrignalTime(num)
    local isShow = timeGainExplainCtrl:isOpen()
    self.originalTimeNode:setVisible(isShow)
    if not isShow then return end
	local groupNum = self.m_isFort and "5" or "2"
	local show = timeGainExplainCtrl:checkShowGainExplain(groupNum)
    self.m_gainExplainBtn:setVisible(show)
	local bottomNodeY = self.m_bottomNode:getPositionY()
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		bottomNodeY = bottomNodeY + Cocos_iPhoneXBottomSpace
    	self.m_resNode:setPositionY(bottomNodeY+170) 
	else
		self.m_resNode:setPositionY(bottomNodeY+192) 
    end
	if not self.oriNodeShortY then
		self.oriNodeShortY = self.m_nodeShortInfo:getPositionY()
	end
	local y = self.oriNodeShortY+20
	self.m_nodeShortInfo:setPositionY(y)
	local m_info = self:getCurArmy()
	local time = m_info:getProperty("time") or 0
	time = time * num
	local timeStr = _lang("53167801")..format_time_q(time)
    self.m_originalTimeLabel:setString(timeStr)
	self.m_originalTimeLabel2:setString(timeStr)
    local fw1 = self.m_originalTimeLabel2:getContentSize().width
    local fw = self.m_originalTimeLabel:getContentSize().width
    if fw>fw1 then
        fw = fw1
    end
    local posX = show and (fw*0.5-30) or (fw*0.5)
    self.m_gainExplainBtn:setPositionX(posX+30)
    self.m_originalTimeLabel:setPositionX(posX)
end

return ProductionSoldierView

