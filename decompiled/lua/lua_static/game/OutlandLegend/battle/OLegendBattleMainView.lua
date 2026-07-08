

local OLegendBattleMainView = class("OLegendBattleMainView", PopupBaseView)
local OLegendBattleEffectCell = require("game.OutlandLegend.battle.OLegendBattleEffectCell")

local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_ChapterController = require("game.OutlandLegend.task.OLegendChapterController").getInstance()
local OL_ReportController = require("game.OutlandLegend.report.OLegendReportController").getInstance()
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()
local OL_ElfDreamController = require("game.OutlandLegend.playAble.ElfDream.OLegendElfDreamController").getInstance()
local OL_GlacierPortController = require("game.OutlandLegend.playAble.GlacierPort.OLegendGlacierPortController").getInstance()

local ccud = cc.UserDefault:getInstance()
local myUid = PlayerInfoController:getUid()

local guidArr = {
	["m_pSpriteArmorLock"] = {nodeName = "m_pSpriteArmorLock" , actionType = 2 , type = 2,  conditions = OLegendItemController.BagType.Armor,spineNode = "m_pNodeArmorLock",spine = nil},
	["m_pSpriteSecWeaponLock"] = {nodeName = "m_pSpriteSecWeaponLock" , actionType = 2 ,type = 2, conditions = OLegendItemController.BagType.SecondaryWeapon,spineNode = "m_pNodeSecWeaponLock",spine = nil},
	["m_pSpriteQBLock"] = {nodeName = "m_pSpriteQBLock" , actionType = 2, type = 2,conditions = OLegendItemController.BagType.Intelligence,spineNode = "m_pNodeQBLock",spine = nil},
	["m_pSpriteBackLock"] = {nodeName = "m_pSpriteBackLock" , actionType = 2 , type = 1,conditions = "56046163",spine = nil,spineNode = "m_pNodeBackLock",scale = 1.2},
	["m_pSpriteQuestLock"] = {nodeName = "m_pSpriteQuestLock" , actionType = 2 , type = 1,conditions = "56046159",spine = nil,spineNode = "m_pNodeQuestLock"},
	["m_pSpriteLogsLock"] = {nodeName = "m_pSpriteLogsLock" , actionType = 2 , type = 1,conditions = "56046158",spine = nil,spineNode = "m_pNodeLogsLock"}, 
	--["m_pNodeShop"] = {nodeName = "m_pNodeShop" , actionType = 1 , type = 1, conditions = "56046174",spine = nil},
	--["m_pNodeOther"] = {nodeName = "m_pNodeOther" , actionType = 1 , type = 1, conditions ="56046160",spine = nil},
}


function OLegendBattleMainView:create(params)

	
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_banner_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OLegend_PlayAble_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_areaBg_face")
	CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_spine_face")
	CCLoadSprite:call("loadDynamicResourceByName", "General_100")

    local view = OLegendBattleMainView.new()
    Drequire("game.OutlandLegend.battle.OLegendBattleMainView_ui"):create(view, 0)
	if view:initView(params) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function OLegendBattleMainView:ctor()
  
	
end

function OLegendBattleMainView:initView(params)
   
    self.ui.m_titleTxt:setString(getLang("52902681"))
	self.ui.m_pNoEnemyTip:setString(getLang("52903279"))

    self.config = params
    
	self.actNumMax = OL_BattleController:getActionNumMax() 
	self.actNumMin = 1
	local key  = myUid.."_".."OLegendBattleNum"
	self.currActNums = cc.UserDefault:getInstance():getIntegerForKey(key, 1)
	if self.currActNums > self.actNumMax then
		self.currActNums = self.actNumMax
	end
     
	self.ui.m_pLabelTTF60:setString(getLang("52902699"))
	
    

    self:initEnemySpine()
	
    self.ivenessLevel =  OL_Controller:getOutlandLegendModle():getSetings_totalEffectivenessLevel()
	self.energyData =  OL_Controller:getOutlandLegendModle():getSetings_energy()
	self.effectTypeData = OL_Controller:getOutlandLegendModle():getSetings_effect_type()
    self.battleModle = OL_BattleController:getBattleModle()
	self.itemModle =  OLegendItemController:getInstance():getItemModle()
	self:refreshActNums()
	self:refreshMPointNode()

    self.weaponTypeData = OL_Controller:getOutlandLegendModle():getOutlandLegendTypeConfig()
   local  isScale ,scale = self:getIsLowView()
	if isScale then
		--scale = (scale < 0.4) and 0.4 or scale 
		self.ui.m_pNodebottom:setScale(scale)
	end 
    self.currEnergy  =  -1
	self.onClickFightButton = true
    self:initGuidArr()
	

    -- self.ui.m_pButtonGuide:setVisible(CCCommonUtilsForLua:isFunOpenByKey("NewGuideScriptDebugOpen")) 
    self.effectCells = {}
    self:setHeroIcon()
	self.isOpenGuide = false 
	self:refreshRedPt()
    return true
end

--前置跳转  

function OLegendBattleMainView:getIsLowView()
	 local rootScale =  640/1336
     
	 local _realSize = cc.Director:getInstance():getOpenGLView():getFrameSize()
     local _realScale = _realSize.width/_realSize.height
    
	 if _realScale <= rootScale then 
		return false,1
	 end 
	 local _winSize = cc.Director:getInstance():getIFWinSize()
	 local _winScale =  _realSize.width/_winSize.width
     
	 
	 local scale  =  (rootScale/_realScale) 

	 if _winScale < 2 then 
		scale =  scale * 0.8  --修正
	 end 
	 return true,scale
	
end 
function OLegendBattleMainView:refreshEnergy(num)
	self.ui.m_pLabelEnergy:setString(num)
end 


function OLegendBattleMainView:refreshBannerAndName(tbl)
	if tbl.name and tbl.name ~= "" then 
		self.ui.m_pLabelName:setString(getLang(tbl.name))
	end 
	
	if tbl.image and tbl.image ~= "" then 
		local sf = CCLoadSprite:call("getSF", tbl.image..".png")
		self.ui.m_pSpriteBanner:setSpriteFrame(sf)
	end 

end 
function OLegendBattleMainView:refreshMPointNode()

	-- m_pSpritePointIcon
	 self.ui.m_pLabelName:setString(getLang(self.config.baseData.area_name))


	 local sf = CCLoadSprite:call("getSF", "banner_oLegend_mPoint_"..self.config.baseData.point_Id..".png")
	 self.ui.m_pSpriteBanner:setSpriteFrame(sf)
 
	 --这里是地图区域的属性
	 local type = self.config.baseData.area_group
	 -- 季风群岛特殊处理
	-- if self.config.baseData.point_Id == "1020" then
	-- 	type = "7"
	-- elseif self.config.baseData.point_Id == "1021" then
	-- 	type = "6"
	-- elseif self.config.baseData.point_Id == "1022" then
	-- 	type = "5"
	-- end

	 local sf = CCLoadSprite:call("getSF", "area_group"..type..".png")
	 self.ui.m_pSpriteAearIcon:setSpriteFrame(sf)
	  
	 self.ui.m_pNodebg:removeAllChildren()
	 local bg = CCLoadSprite:call("createSprite","bg_oLegend_area_"..type..".png" )
	 bg:setAnchorPoint(ccp(0.5,1))
	 self.ui.m_pNodebg:addChild(bg)
end 

--更新装备信息
function OLegendBattleMainView:refreshEquipment()
    
	local  main_weapon = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.Weapon)
	local  armor = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.Armor)
	local  subWeapon = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.SecondaryWeapon)
	local  intelligence = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.Intelligence)
    
	
	self.ui.m_pSpriteMEQ:setVisible(false)
	self.ui.m_pSpriteSecWeapon:setVisible(false)
	self.ui.m_pSpriteArmor:setVisible(false)
	self.ui.m_pSpriteIntelligence:removeAllChildren()
	self.ui.m_pSpriteAttMEQ:setVisible(false)
    
	self.ui.m_pNodeSEQ2:setVisible(false)
	self.ui.m_pNodeQB:setVisible(false)
	
	self.ui.m_pSpriteBgQB:setVisible(not intelligence)
	self.ui.m_pSpriteBgSecWeapon:setVisible(not subWeapon)
	self.ui.m_pSpriteBgMEQ:setVisible(not main_weapon)
	self.ui.m_pSpriteBgArmor:setVisible(not armor)

	if main_weapon then 
		self.ui.m_pSpriteMEQ:setVisible(true)
		local sf = CCLoadSprite:call("getSF", main_weapon.config.icon..".png")
		self.ui.m_pSpriteMEQ:setSpriteFrame(sf)
        
		local   weaponData = self.weaponTypeData[main_weapon.config.power_type]

		local sf = CCLoadSprite:call("getSF", weaponData.mini_icon..".png")
		self.ui.m_pSpriteAttMEQ:setSpriteFrame(sf)
		self.ui.m_pSpriteAttMEQ:setVisible(true)
		
	end 
     
	if subWeapon then 
		self.ui.m_pSpriteSecWeapon:setVisible(true)
		self.ui.m_pNodeSEQ2:setVisible(true)
		local sf = CCLoadSprite:call("getSF", subWeapon.config.icon..".png")
		self.ui.m_pSpriteSecWeapon:setSpriteFrame(sf)
	    self.ui.m_pLabelNumSecWeapon:setVisible(true)
		self.ui.m_pLabelNumSecWeapon:setString(subWeapon.info.count)
	else 
		self.ui.m_pLabelNumSecWeapon:setVisible(false)
		self.ui.m_pNodeSEQ2:setVisible(false)
	end 


	if armor then 
		self.ui.m_pSpriteArmor:setVisible(true)
		local sf = CCLoadSprite:call("getSF", armor.config.icon..".png")
		self.ui.m_pSpriteArmor:setSpriteFrame(sf)
	end 
    
	if intelligence then 
	
		self.ui.m_pNodeQB:setVisible(true)
	--	local sf = CCLoadSprite:call("getSF", intelligence.config.icon..".png")
        
	 	local tbl = {itemId = intelligence.config.id,type = 9, num = 0}

		LibaoCommonFunc.createItemInfoShow(tbl,self.ui.m_pSpriteIntelligence,56, nil,nil, nil, false)
		self.ui.m_pLabelNumIntelligence:setString(intelligence.info.count)
		self.ui.m_pLabelNumIntelligence:setVisible(true)
	else 
		self.ui.m_pLabelNumIntelligence:setVisible(false)
		self.ui.m_pNodeQB:setVisible(false)
	end 
	
end 


function OLegendBattleMainView:refreshEffect()
	--{"luck":0,"monsterIds":"56152103","powerBonus":0,"location":"1001","power":100,"powerType":1}
	local itemId = OL_BattleController.mFightInfo.mainWeapon
	local fightEffectData = OL_BattleController.mFightEffect
	local tbl = OLegendItemController:getInstance():getEffectList(itemId,fightEffectData)
    for idx = 1, #tbl do
      --  self.ui["m_pNodeEffect"..idx]:removeAllChildren()
	    local data = tbl[idx]
	     
        if data and (not self.effectCells[data.effectType])then
            local effectNode = OLegendBattleEffectCell:create(data)
            effectNode:setPosition(ccp(-60,-66))
            self.ui["m_pNodeEffect"..idx]:addChild(effectNode)
			self.effectCells[data.effectType] = effectNode
		else
			if data then 
				self.effectCells[data.effectType]:updateView(data)
			end 
			
        end
    end
end 

function OLegendBattleMainView:refreshPlayAbleView(parmas)

	local view =  OL_PlayAbleController:getPlayingMethodView(parmas)
	local size =  view:getViewContentSize()
	self.ui.m_pNodePlayAble:removeAllChildren()
	view:setPosition(ccp(-size.width/2,-size.height))
	self.ui.m_pNodePlayAble:addChild(view)
end 


--使用体力
function OLegendBattleMainView:onControlEnergy()

	local view =  Drequire("game.OutlandLegend.bag.OLegendItemUesEnergyView"):create()
	PopupViewController:addPopupView(view)

	
end 

function OLegendBattleMainView:onButtonGuide()
	if CCCommonUtilsForLua:isFunOpenByKey("NewGuideScriptDebugOpen") then 
		local view = Drequire("game.VisualStorySystem.ScriptGuideGMView"):create()
		PopupViewController:addPopupView(view)
	end
end 

function OLegendBattleMainView:onButtonMEQ()
	local parmas = {}
	parmas.itemType = OLegendItemController.BagType.Weapon
	parmas.alreadyEquipped =OL_BattleController:getEquipedItemId(OLegendItemController.BagType.Weapon)
	local view =  Drequire("game.OutlandLegend.bag.OLegendItemUesEquipmentView"):create(parmas)
	PopupViewController:addPopupView(view)
end 

function OLegendBattleMainView:onCloseClick()
    local function confirmFunc()
		PopupViewController:call("removeAllPopupView")
	end
	local dialog = YesNoDialog:show(getLang("52903085"), confirmFunc)
	dialog:call("showCancelButton")
end

function OLegendBattleMainView:onButtonQuest()

	if not self:checkGuideClick("m_pSpriteQuestLock") then 
		
		LuaController:flyHint("", "", getLang("52903731"))
		return 
	end 
	OL_ChapterController:openChapterView()

end

--胜率描述
function OLegendBattleMainView:onButtonInfo()
  
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang('52903275'),{title = getLang("681820")})
	PopupViewController:addPopupView(view)

end

function OLegendBattleMainView:checkOpenEquipment(parmas)

	local arr = OLegendItemController:getInstance():getItemModle():getItemByType(parmas.itemType) or {}
	if  next(arr) == nil then 

		if parmas.itemType == OLegendItemController.BagType.Armor then 
			LuaController:flyHint("", "", getLang("52903286"))
		elseif parmas.itemType == OLegendItemController.BagType.SecondaryWeapon then
			LuaController:flyHint("", "", getLang("52903287"))
		elseif parmas.itemType == OLegendItemController.BagType.Intelligence then
			LuaController:flyHint("", "", getLang("52903288"))
		end 
		
		return false 
	end 

	return true
end 
--替换/装备 防具
function OLegendBattleMainView:onButtonArmor()

	local parmas = {}
	parmas.itemType = OLegendItemController.BagType.Armor
	parmas.alreadyEquipped = OL_BattleController:getEquipedItemId(OLegendItemController.BagType.Armor)
     
	if not self:checkOpenEquipment(parmas) then 
		return 
	end 
	self:checkGuideClick("m_pSpriteArmorLock")
	local view =  Drequire("game.OutlandLegend.bag.OLegendItemUesEquipmentView"):create(parmas)
	PopupViewController:addPopupView(view)
end 



function OLegendBattleMainView:runEnergyScaleAction(node,num)

	local currScale = node:getScale()
	local scaleTo = cc.ScaleTo:create(0.2,1.2)
	local scaleTo1 = cc.ScaleTo:create(0.2,0.8)
	local scaleTo2 = cc.ScaleTo:create(0.2,currScale)

	local function callback()
		node:stopAllActions()
		node:setScale(currScale)
	end 

	local function callback1()
		self:runEnergyUpactionAction(num,30)
	end 

    local func = cc.CallFunc:create(callback)
	local func1 = cc.CallFunc:create(callback1)
	local sequence = cc.Sequence:create(scaleTo,func1,scaleTo1,scaleTo2,func)
	node:runAction(sequence)

end 

function OLegendBattleMainView:setHeroIcon()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")

	local info_pic = playerInfo:getProperty("pic") 

	local head = CCLoadSprite:call("createSprite", info_pic..".png")
    if not head then 
		head = CCLoadSprite:call("createSprite", "g044.png")
	end 
	head:setContentSize(cc.size(136,136))
	CCCommonUtilsForLua:setSpriteMaxSize(head, 136, true)
	local size = head:getContentSize()
    local node = self:setMaskIcon(head)

	node:setScale(0.7)
    self.ui.m_pNodeHead:addChild(node)
end 

function OLegendBattleMainView:setMaskIcon(sp)
    local stencilNode = cc.DrawNode:create()
  --  local stencilNode = CCLoadSprite:createSprite("Btn_shoucang.png")
	stencilNode:drawSolidCircle(ccp(0,0),70,0,50,ccc3(255,255,255))
   -- stencilNode:setScale(1.8)
    local clip = ClipWithShapeNode:call("create")
    clip:call("setStencil", stencilNode)
    clip:addChild(sp)
    clip:call("setAlphaThreshold", 0.05)
    clip:call("setInverted", false)
    return clip
end

function OLegendBattleMainView:runEnergyUpactionAction(num,dy)
	
	local node = cc.Node:create()
    local t_name = cc.LabelTTF:create()
    
	dy = num >= 0 and  -dy or dy
	t_name:setColor(num >= 0 and cc.c3b(0,255,0)  or cc.c3b(255,0,0))
	local str  = num >= 0 and "+"..num or num
	t_name:setFontSize(22)
	t_name:setAnchorPoint(cc.p(1,0.5))
    t_name:setString(str)
	node:addChild(t_name)
   
	
	self.ui.m_pNodePower:addChild(node)

	local function callBack()
	   node:removeFromParent()
	end 

	
	

	local moveto = cc.MoveTo:create(0.5, cc.p(0, -dy))
	local func = cc.CallFunc:create(callBack)
	local sequence = cc.Sequence:create(moveto, func)
	node:runAction(sequence)

end

--替换/装备 复武器
function OLegendBattleMainView:onButtonSecWeapon()
	local parmas = {}
	parmas.itemType = OLegendItemController.BagType.SecondaryWeapon
	parmas.alreadyEquipped = OL_BattleController:getEquipedItemId(OLegendItemController.BagType.SecondaryWeapon)

	if not self:checkOpenEquipment(parmas) then 
		return 
	end 
    
	self:checkGuideClick("m_pSpriteSecWeaponLock")
	local view =  Drequire("game.OutlandLegend.bag.OLegendItemUesEquipmentView"):create(parmas)
	PopupViewController:addPopupView(view)
end 




--选择情报按钮
function OLegendBattleMainView:onButtonQB()
	local parmas = {}
	parmas.itemType = OLegendItemController.BagType.Intelligence
	parmas.alreadyEquipped = OL_BattleController:getEquipedItemId(OLegendItemController.BagType.Intelligence)

	if not self:checkOpenEquipment(parmas) then 
		return 
	end 
    
	self:checkGuideClick("m_pSpriteQBLock")

	local view =  Drequire("game.OutlandLegend.bag.OLegendItemUesEquipmentView"):create(parmas)
	PopupViewController:addPopupView(view)
  
end

  
function OLegendBattleMainView:refreshActNums()
	self.ui.m_pLabelActNums:setString(self.currActNums)

	self.ui.m_pLabelAtk:setString(getLang("52903485",self.currActNums))


	self:updateFightButton(true)
	gNotifierCenter:trigger("OLegendBattle_ActionChange",{num = self.currActNums})
end 

--行动次数变化
function OLegendBattleMainView:onAddClick()

	self.currActNums   =  self.currActNums + 1
	self.currActNums = self.currActNums <= self.actNumMax and self.currActNums or self.actNumMax
	self:refreshActNums()

end
function OLegendBattleMainView:onSubClick()

  	self.currActNums   =  self.currActNums - 1 
	self.currActNums = self.currActNums >= self.actNumMin and self.currActNums or self.actNumMin
	self:refreshActNums()

end


function OLegendBattleMainView:getEnemyRate(power,powerBonus,luck,enemypower,effect)
  
  local  luckVlue = math.floor(math.min(1.4,effect) * luck) 
  local  weapon  = effect * (power *(1 + powerBonus /100 ))
  local molecule = 	weapon  +  2 * (luckVlue * luckVlue) 
  local  denominator =  weapon + enemypower
  
   return molecule/denominator

end 

function OLegendBattleMainView:updateFightButton(isTips)
    
	
	local isEnoughtEnergy = self.currActNums * self.energyData.consume <= OL_BattleController.mEnergy
	 
	 self.ui.m_pLabelActNums:setColor(isEnoughtEnergy and cc.c3b(255,255,255) or cc.c3b(255,0,0))
	
	 local playAbleAction =  OL_PlayAbleController:getCanActionConditions()


	 if not isEnoughtEnergy and OL_BattleController.mEnergy ~= -1  and  isTips then 
		LuaController:flyHint("","",getLang("52903588"))
	 end 
	 self.ui.m_pButtonFight:setEnabled(self.onClickFightButton and #OL_BattleController.mMasterGroup > 0 and isEnoughtEnergy and playAbleAction)
	 if OL_Controller.currPointId == "1019" then -- 冰河口岸特殊处理
		local tabStatus = OL_GlacierPortController:getGlacierPortTabStatus()
		if tabStatus then 
			self.ui.m_pButtonFight:setEnabled(false)
		end
	end
end 
--信息一次刷新 现在这里计算 概率，后续到管理类
function OLegendBattleMainView:refreshOLegendBattleEffect()
	 
	 self:refreshEffect()
    
	 local arr =  OL_BattleController.mMasterGroup
	 if OL_Controller.currPointId == "1019" then -- 冰河口岸特殊处理
		local tabStatus = OL_GlacierPortController:getGlacierPortTabStatus()
		self.ui.m_pNodeSign:setVisible(false)
		arr = tabStatus and {} or arr
	else
		self.ui.m_pNodeSign:setVisible(#arr <= 0)
	 end
	 self:updateFightButton()
	 self.ui.m_pButtonEnemyInfo:setEnabled(#arr > 0)
	 self.ui.m_pScale9SpriteLine:setVisible(#arr > 0)
	 self.ui.m_pNodeActionSpine:setVisible(#arr > 0)
	 self.ivenessLeveldata = nil
	 if #arr <= 0 then 
		-- if OL_BattleController:getNoneEnemyTips() ~= "" then 
		-- 	self.ui.m_pLabelPer:setString(getLang(OL_BattleController:getNoneEnemyTips()))
		-- else 
		 --	self.ui.m_pLabelPer:setString("1111")
		-- end 
		self.ui.m_pLabelPer:setColor(cc.c3b(255,255,255))
		self.ui.m_pLabelPer:setString(getLang("52903279"))
		self.ui.m_pLabelPer:setVisible(false)
		self.ui.m_pLabelTTF60:setVisible(false)
		self.ui.m_pNoEnemyTip:setVisible(true)

		local bg = "ui_oLegend_xiangqingdi_hong"..".png"
    
		local sf = CCLoadSprite:call("getSF", bg)
		
		if sf then 
		   self.ui.m_pSpritebg1:setSpriteFrame(sf)
		end 
        local  intelligence = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.Intelligence)
		if intelligence and intelligence ~= "" then 
			if  not  (self.config.baseData.point_Id == "1011"  
				or self.config.baseData.point_Id == "1002" 
				or self.config.baseData.point_Id == "1007") 
			then 

				LuaScriptGuideController:getInstance():push("54073545")  --主页面引导
			else 
				self.isOpenGuide = true 
			end 
		end  

		return 
	 end
	self.ui.m_pLabelPer:setVisible(true)
	self.ui.m_pLabelTTF60:setVisible(true)
	self.ui.m_pNoEnemyTip:setVisible(false)
     
	local powerType = OL_BattleController.mFightEffect.powerType
	local power = OL_BattleController.mFightEffect.power
	local powerBonus = OL_BattleController.mFightEffect.powerBonus
	local luck = OL_BattleController.mFightEffect.luck
	local masterEffectArr = OL_BattleController.masterEffectArr

	if OL_Controller.currPointId == "1014" then -- 梦境战斗
		power = math.floor(OL_ElfDreamController.dreamEnergy/100 * power)
	end
	self.enemyRateData = {}

	local total = 0
	for _, v in pairs(arr) do
		local data = self.battleModle:getOLBattleEnemyInfo(v.monsterId)
		local effectId = self.battleModle:getOLBattleEnemyEffectByData(data, powerType)
		local rateData = {}
		local enemyPower = v.power
		rateData.monsterId = v.monsterId
		rateData.name = data.name
		rateData.image = data.image
		rateData.icon = data.icon
		local effectData = {power = power,luck = luck,enemyPower = enemyPower}

		local rate = (effectId > 0) and (tonumber(self.effectTypeData[tostring(effectId)]) or 0) / 100 or 0
		effectData = self.battleModle:getOutlandBuffEfect(masterEffectArr, effectData, v.monsterId)

		local tmpRate = self:getEnemyRate(effectData.power, powerBonus, effectData.luck, effectData.enemyPower, rate)
		total = total + tmpRate
		rateData.rate = tmpRate

		table.insert(self.enemyRateData, rateData)
		
	 end 
     
	 local per = math.min(total * 100 /#arr,99) 
	
      
	
	 for _ ,v in pairs(self.ivenessLevel) do
		if v.min <= per and per <= v.max then 
			self.ivenessLeveldata = v 
		end 
	 end 
     

    if  self.ivenessLeveldata then 
		local bg = (self.ivenessLeveldata.bg or "ui_oLegend_xiangqingdi_hong")..".png"
		
		local sf = CCLoadSprite:call("getSF", bg)
		
		if sf then 
			self.ui.m_pSpritebg1:setSpriteFrame(sf)
		end 


		self.ui.m_pLabelPer:setString(getLang(self.ivenessLeveldata.name))
		local   lineSize  = self.ui.m_pLabelPer:getContentSize()
		self.ui.m_pScale9SpriteLine:setContentSize(cc.size(lineSize.width,8))
		self.ui.m_pScale9SpriteLine:setColor(self.ivenessLeveldata.color or cc.c3b(255,255,255))
		self.ui.m_pLabelPer:setColor(self.ivenessLeveldata.color or cc.c3b(255,255,255))

    end 

	
	
end 

function OLegendBattleMainView:refreshIntoFight(tbl)

	self:refreshEquipment()
	self:refreshOLegendBattleEffect()
    
	
	if tbl.miniType and tbl.miniType ~=  "" then 

		OL_PlayAbleController:setPlayingMethod(tonumber(tbl.miniType))
		OL_PlayAbleController:synchronizeInformation(tbl.miniInfo,tbl.levelId)
		self:updateFightButton()
		self:refreshPlayAbleView(tbl.miniInfo)

	end 
end 

function OLegendBattleMainView:updateGlacierPortView()
	self:updateFightButton()
	self:refreshOLegendBattleEffect()
end 

function OLegendBattleMainView:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end

function OLegendBattleMainView:updateTime(dt)
   local ds = OL_BattleController:getRegainEnergyTime()
   if ds > 0 then 
	--	self.ui.m_pLabelTime:setString(format_time(ds))
   else 
    	self:closeSchedule()
		OL_BattleController:requestEnergy()
   end 
end 
function OLegendBattleMainView:updateEnergy()

	self:refreshEnergy(OL_BattleController.mEnergy)
	self:refreshActNums()
	 self:closeSchedule()
     
	 
	 if self.currEnergy ~=  OL_BattleController.mEnergy and self.currEnergy ~= -1 then 
		
	    self:runEnergyScaleAction(self.ui.m_pLabelEnergy,OL_BattleController.mEnergy - self.currEnergy )
		
	 end 
     
	if  self.currEnergy ~=  OL_BattleController.mEnergy or  self.currEnergy == -1 then 
		self.currEnergy = OL_BattleController.mEnergy
	end 
	local ds = OL_BattleController:getRegainEnergyTime()

	if OL_BattleController.mEnergy < self.energyData.max and  ds > 0 then 
         
		 self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
	     self:updateTime()
        
	end 
	
end 

function OLegendBattleMainView:fightEnd()
	self:closeSchedule()
	self.onClickFightButton = true
    self:updateFightButton()
	
	local masterEffectArr = OL_BattleController.masterEffectArr
	if #masterEffectArr > 0 or OL_Controller.currPointId == "1014" then
		self:refreshOLegendBattleEffect() -- 战斗结束刷新难度显示
	end
end 

function OLegendBattleMainView:refreshFightResult(tbl)
	
	self:refreshEquipment()
	self:closeSchedule()

	local fightResult = tbl.fightResult or {}
	local view =  Drequire("game.OutlandLegend.battle.OLegendBattleFightActionView"):create(fightResult,self.currActNums)
	PopupViewController:addPopupView(view)
	
end 

function OLegendBattleMainView:forceChangePoint(tbl)
	self:closeSchedule()
	--self:AmoveToMapPointtOnce(tbl.mPointId)
	self.ui.m_pNodePlayAble:removeAllChildren()
	local isInMini = tbl.inMini or false
	local parmas = OL_MapController:getMapPointInfo(tbl.mPointId)
	self.config = parmas
	OL_BattleController:requestFightPanle(parmas.baseData.point_Id,isInMini)
	self:refreshMPointNode()
end 

function OLegendBattleMainView:playAbleChangeStage(tbl)
    
	local data = tbl
	local function playResult ()
		self:refreshPlayAbleView(data)
	end
	runTimeDelayFunc(self, playResult, 1)
	
end 
--怪物胜率详情
function OLegendBattleMainView:openView()
	local parmas = {}
	parmas.itemType = OLegendItemController.BagType.Intelligence
	parmas.alreadyEquipped = OL_BattleController:getEquipedItemId(OLegendItemController.BagType.Intelligence)

	if not self:checkOpenEquipment(parmas) then 
		return 
	end 
    
	self:checkGuideClick("m_pSpriteQBLock")

	local view =  Drequire("game.OutlandLegend.bag.OLegendItemUesEquipmentView"):create(parmas)
	PopupViewController:addPopupView(view)
end 

function OLegendBattleMainView:refreshItemNums(itemId)
    
	local subWeaponId  = OL_BattleController:getEquipedItemId(OLegendItemController.BagType.SecondaryWeapon)
	local intelligenceId  = OL_BattleController:getEquipedItemId(OLegendItemController.BagType.Intelligence)
	if subWeaponId == itemId   and subWeaponId ~= "" then 
		local  subWeapon = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.SecondaryWeapon)
		if subWeapon then 
			self.ui.m_pLabelNumSecWeapon:setString(subWeapon.info.count)
		end 
	end 

	if intelligenceId == itemId  and intelligenceId ~= "" then 
	    local  intelligence = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.Intelligence)
		if intelligence then 
			self.ui.m_pLabelNumIntelligence:setString(intelligence.info.count)
		end   
	end 
	

	
end 


function OLegendBattleMainView:onEnter()

	gNotifierCenter:listen("outlandLegend_UpdateFightEffect", self.refreshOLegendBattleEffect, self)
	gNotifierCenter:listen("outlandLegend_UpdateEnergy", self.updateEnergy, self)
	gNotifierCenter:listen("outlandLegend_IntoFight", self.refreshIntoFight, self)
	gNotifierCenter:listen("outlandLegend_updateEquipment", self.refreshEquipment, self)
	gNotifierCenter:listen("outlandLegend_fightResult", self.refreshFightResult, self)
	gNotifierCenter:listen("outlandLegend_fightEnd", self.fightEnd, self)
	gNotifierCenter:listen("outlandLegend_force_change_point", self.forceChangePoint, self)
	gNotifierCenter:listen("outlandLegend_playAble_change_stage", self.playAbleChangeStage, self)
	gNotifierCenter:listen("outlandLegend_playAble_refreshView", self.refreshBannerAndName, self)
	gNotifierCenter:listen("outlandLegend_playAble_hideBg", self.refreshHideBg, self)
	gNotifierCenter:listen("outlandLegend_updateRedPt", self.refreshUpdate, self)
	gNotifierCenter:listen("outlandLegend_playAble_update_fight_button", self.updateFightButton, self)
	gNotifierCenter:listen("outlandLegend_refreshTjRed", self.refreshRedPt, self)
	gNotifierCenter:listen("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
	gNotifierCenter:listen("outlandLegend_chapterRewardStatus", self.refreshRedPt, self)
	gNotifierCenter:listen("outlandmini.zombies.update", self.updateFightButton, self)
	gNotifierCenter:listen("outland_mini_ghost_open_close", self.updateFightButton, self)
	gNotifierCenter:listen("outland_GlacierPort_switchTab",self.updateGlacierPortView, self)
	gNotifierCenter:listen("outland_GlacierPort_battleMonster",self.refreshOLegendBattleEffect, self)
	gNotifierCenter:listen("outland_GlacierPort_Sailing",self.onButtonBack, self)

	registerScriptObserver(self, self.guidecheck, "Msg_Oldking_Information_2")
	registerScriptObserver(self, self.openView, "Msg_Oldking_Information_Open")
  --  CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	if self.config.baseData.point_Id == "1013" or self.config.baseData.point_Id == "1014" then
	    OL_BattleController:requestFightPanle(self.config.baseData.point_Id,true)
	else
	    OL_BattleController:requestFightPanle(self.config.baseData.point_Id)
	end
    self:updateEnergy()
    self:registerGuide()
	self:actionGuide()
end 

function OLegendBattleMainView:actionGuide()

	if self.config.baseData.point_Id == "1001" then 
		LuaScriptGuideController:getInstance():push("54073543")  --主页面引导
	elseif self.config.baseData.point_Id == "1011" then 
		LuaScriptGuideController:getInstance():push("54073547")  --迷雾森林
	elseif self.config.baseData.point_Id == "1002" then 
		LuaScriptGuideController:getInstance():push("54073548")  --主页面引导
	elseif self.config.baseData.point_Id == "1007" then 
		LuaScriptGuideController:getInstance():push("54073549")  --主页面引导
	elseif self.config.baseData.point_Id == "1004" then 
		LuaScriptGuideController:getInstance():push("54073551")  --地窖
	elseif self.config.baseData.point_Id == "1010" then 
		LuaScriptGuideController:getInstance():push("54073553")  --异鬼
	elseif self.config.baseData.point_Id == "1013" then 
		LuaScriptGuideController:getInstance():push("54073554")  --月光
	elseif self.config.baseData.point_Id == "1014" then 
		LuaScriptGuideController:getInstance():push("54073552")  --梦境
	end 
    
end 
function OLegendBattleMainView:refreshHideBg()
	self.ui.m_pNodebg:setVisible(false)
end 

function OLegendBattleMainView:initEnemySpine()
    
	
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .. "sk_oLegend_effect.json"
	local atlas = dpath .. "sk_oLegend_effect.atlas"


	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.m_expSpine = IFSkeletonAnimation:call("create", json, atlas)

		if self.m_expSpine then 
			self.m_expSpine:setAnimation(0, "animation", true)
			self.ui.m_pNodeActionSpine:addChild(self.m_expSpine)
		end 
		
		self.ui.m_pNodeActionSpine:setVisible(false)
	end

	local plistPath = dpath .. "skinparticle/yigui_tishiguang_lizi.plist"
	local particle = ParticleController:call("createParticleForLua", plistPath)
	if particle then
		--particle:setPositionY(50)
		self.ui.m_pNodeActionSpine:addChild(particle)
	end
end 
--怪物胜率详情
function OLegendBattleMainView:onExit()
     
	self:closeSchedule()
	gNotifierCenter:ignore("outlandLegend_UpdateFightEffect", self.refreshOLegendBattleEffect, self)
	gNotifierCenter:ignore("outlandLegend_UpdateEnergy", self.updateEnergy, self)
	gNotifierCenter:ignore("outlandLegend_IntoFight", self.refreshIntoFight, self)
	gNotifierCenter:ignore("outlandLegend_updateEquipment", self.refreshEquipment, self)
	gNotifierCenter:ignore("outlandLegend_fightResult", self.refreshFightResult, self)
	gNotifierCenter:ignore("outlandLegend_fightEnd", self.fightEnd, self)

	gNotifierCenter:ignore("outlandLegend_force_change_point", self.forceChangePoint, self)
	gNotifierCenter:ignore("outlandLegend_playAble_change_stage", self.playAbleChangeStage, self)
	gNotifierCenter:ignore("outlandLegend_playAble_refreshView", self.refreshBannerAndName, self)
	gNotifierCenter:ignore("outlandLegend_playAble_hideBg", self.refreshHideBg, self)
	gNotifierCenter:ignore("outlandLegend_updateRedPt", self.refreshUpdate, self)
	gNotifierCenter:ignore("outlandLegend_playAble_update_fight_button", self.updateFightButton, self)
	gNotifierCenter:ignore("outlandLegend_refreshTjRed", self.refreshRedPt, self)
	gNotifierCenter:ignore("MSG_OLEGEND_TOOL_REFRESH", self.refreshItemNums, self)
	gNotifierCenter:ignore("outlandLegend_chapterRewardStatus", self.refreshRedPt, self)
	gNotifierCenter:ignore("outlandmini.zombies.update", self.updateFightButton, self)
	gNotifierCenter:ignore("outland_mini_ghost_open_close", self.updateFightButton, self)
	gNotifierCenter:ignore("outland_GlacierPort_switchTab",self.updateGlacierPortView, self)
	gNotifierCenter:ignore("outland_GlacierPort_battleMonster",self.refreshOLegendBattleEffect, self)
	gNotifierCenter:ignore("outland_GlacierPort_Sailing",self.onButtonBack, self)



	unregisterScriptObserver(self, "Msg_Oldking_Information_2")
	unregisterScriptObserver(self, "Msg_Oldking_Information_Open")
	
	-- LuaScriptGuideController:getInstance():rmUI("UI_AREA_OldKing_Difficulty_Btn")
	-- LuaScriptGuideController:getInstance():rmUI("UI_AREA_OldKing_Atk_Btn")
	-- LuaScriptGuideController:getInstance():rmUI("UI_AREA_OldKing_EquipquipInformation_Btn")
end

function OLegendBattleMainView:guidecheck()

	if self.isOpenGuide then 
		LuaScriptGuideController:getInstance():push("54073545")  --主页面引导
	end 
		
end 
--怪物胜率详情
function OLegendBattleMainView:onButtonEmemyInfo()

	self.ui.m_pNodeActionSpine:setVisible(false)
	local view = Drequire("game.OutlandLegend.battle.OLegendBattleEvaluationView"):create(self.enemyRateData)
    PopupViewController:addPopupView(view)
end

function OLegendBattleMainView:onButtonEffect()
	local view = Drequire("game.OutlandLegend.battle.OLegendBattleEffectView"):create()
    PopupViewController:addPopupView(view)
end

--回到地图UI
function OLegendBattleMainView:onButtonBack()
     
	if not self:checkGuideClick("m_pSpriteBackLock") then 
		
		LuaController:flyHint("", "", getLang("52903731"))
		return 
	end 
	
    self:call("closeSelf")
	gNotifierCenter:trigger("outlandLegend_check_unlock")
    
end



function OLegendBattleMainView:shakeScreen(node, shakeTime, shakeAmplitude,callback)
    local function shakeAction()
        local sequence = {}
        local duration = shakeTime / 10
        local xOffset, yOffset

        for i = 1, 10 do
            xOffset = math.random(-shakeAmplitude, shakeAmplitude)
            yOffset = math.random(-shakeAmplitude, shakeAmplitude)

            local moveBy = cc.MoveBy:create(duration, cc.p(xOffset, yOffset))
            table.insert(sequence, moveBy)

            local moveBack = cc.MoveBy:create(duration, cc.p(-xOffset, -yOffset))
            table.insert(sequence, moveBack)
        end
		local callfunc = cc.CallFunc:create(callback)
        local action = cc.Sequence:create(unpack(sequence),callfunc)
        return action
    end

    node:runAction(shakeAction())
end

	
function OLegendBattleMainView:registerGuide()
	LuaScriptGuideController:getInstance():addUI("OldKing_Difficulty_Btn", self.ui.m_pButtonEnemyInfo)
	LuaScriptGuideController:getInstance():addUI("OldKing_Atk_Btn", self.ui.m_pButtonFight)
	LuaScriptGuideController:getInstance():addUI("OldKing_EquipquipInformation_Btn", self.ui.m_pButtonQB)
end 
function OLegendBattleMainView:spineEventHandler(event)
	
	local ani_name = event.eventData.name
	if ani_name == "attack" then
	   local sprite =   CCLoadSprite:createSprite("card_oLegend_enemy_1002.png")
	   sprite:setZOrder(1)
	   self.ui.m_pNodeSpine:addChild(sprite)
	end

end
function OLegendBattleMainView:onButtonFight()
	
	local  intelligence = OL_BattleController:getEquipedItemData(OLegendItemController.BagType.Intelligence)
     
	local key  = myUid.."_".."OLegendBattleNum"
    ccud:setIntegerForKey(key, self.currActNums)
	cc.UserDefault:getInstance():flush()
	

	local function confirmFunc1()
		if intelligence and  tonumber(intelligence.info.count)  < tonumber(self.currActNums)  then 
			local function confirmFunc()
				OL_BattleController:requestFight(self.config.baseData.point_Id,tonumber(intelligence.info.count))
				self.onClickFightButton = false 
				self:updateFightButton()
			end
			local dialog = YesNoDialog:show(getLang("52903342",intelligence.info.count), confirmFunc)
			dialog:call("showCancelButton")
		else 
			OL_BattleController:requestFight(self.config.baseData.point_Id,self.currActNums)
			self.onClickFightButton = false 
			self:updateFightButton()
		end 
	end
    
	if self.ivenessLeveldata and  self.ivenessLeveldata.confirmation == 1 then 
		local dialog1 = YesNoDialog:show(getLang("52903599"), confirmFunc1)
		dialog1:call("showCancelButton")
	else 
		confirmFunc1()
	end 

end 

function OLegendBattleMainView:onButtonLogs()

	
	if not self:checkGuideClick("m_pSpriteLogsLock") then 
		
		LuaController:flyHint("", "", getLang("52903731"))
		return 
	end 
	local view = Drequire("game.OutlandLegend.report.OLegendReportView"):create({tab=1})
    PopupViewController:addPopupView(view)
end

function OLegendBattleMainView:onButtonShop()
	if self.config.baseData.exchange == nil then
		LuaController:flyHint("", "", getLang("52903478"))
		return
	end

	local view = Drequire("game.OutlandLegend.shop.OLegendShopView"):create(self.config.baseData)
	PopupViewController:addPopupView(view)
end

function OLegendBattleMainView:onButtonOther()

	local view = Drequire("game.OutlandLegend.bag.OLegendStoreView"):create()
	PopupViewController:addPopupView(view)
end

function OLegendBattleMainView:setGuidSpine(node,scale)
	local nodeRoot = cc.Node:create()
	
	local arr = {"skinparticle/yigui_tishiguang_a.plist","skinparticle/yigui_tishiguang_b.plist"}
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	for i = 1, #arr do
		local resName =  dpath .. arr[i] 
		local particle = ParticleController:call("createParticleForLua", resName)
		if particle then
		
			nodeRoot:addChild(particle)
		
		end
	end
--	nodeRoot:setPosition(ccp(x,y))
    if scale then 
		nodeRoot:setScale(scale)
	end 
	node:addChild(nodeRoot)
	return nodeRoot
end 

function OLegendBattleMainView:cleanGuidArr()
	for _, v  in pairs(guidArr) do 
		local key  = myUid.."_"..v.nodeName
		local state = ccud:setIntegerForKey(key, 0)
		cc.UserDefault:getInstance():flush()
	end 
	
end 
function OLegendBattleMainView:initGuidArr()

	for _, v  in pairs(guidArr) do 
		local key  = myUid.."_"..v.nodeName
		local state = ccud:getIntegerForKey(key, 0)
         
		local node = self.ui[v.nodeName]
		if state == 0 then -- 没有引导 默认没开启
			node:setVisible(true)
		elseif state == 1 then --播放过引导 但是没有点击 有spine特效
			node:setVisible(false)
			v.spine = self:setGuidSpine(self.ui[v.spineNode],v.scale)
		elseif state >= 2 then --点击过直接🪖
			node:setVisible(false)
		end 
	end 
	self:updateGuidArr()
end 

function OLegendBattleMainView:isGuideOpen(v)
	local key  = myUid.."_"..v.nodeName
	local state = ccud:getIntegerForKey(key, 0)

	local is_open = false 

	if state == 0 then -- 没有引导 默认没开启
		if v.type == 2 then 
			local arr = OLegendItemController:getInstance():getItemModle():getItemByType(v.conditions) or {}
		    if next(arr) ~= nil then
				is_open = true
			end 
		else 
			if OL_Controller.guideList[v.conditions] == "1" then 
				is_open = true
			end 
		end 
	end 
   
	return is_open
end 
function OLegendBattleMainView:updateGuidArr()

	for _, v  in pairs(guidArr) do 
		local key  = myUid.."_"..v.nodeName
		local state = ccud:getIntegerForKey(key, 0)
		local node = self.ui[v.nodeName]

		if self:isGuideOpen(v) then 
			local function callback()
				node:stopAllActions()
				node:setVisible(false)
				v.spine = self:setGuidSpine(self.ui[v.spineNode],v.scale)
				ccud:setIntegerForKey(key,1)
				cc.UserDefault:getInstance():flush()
			end
			self:shakeScreen(node,1,20,callback)
		end 
	end 
	
end 
 
function OLegendBattleMainView:checkGuideClick(nodeName)

	local key  = myUid.."_"..nodeName
	local state = ccud:getIntegerForKey(key, 0)
	
	if  state == 0 then 
		return false 
	end 
	if state == 1 then 
		local data = guidArr[nodeName] 
		if data and data.spine ~= nil then 
			data.spine:removeFromParent()
		end 

		ccud:setIntegerForKey(key, 2)
		cc.UserDefault:getInstance():flush()
	end 
    
	return true 

end 

function OLegendBattleMainView:refreshUpdate()
	self:updateGuidArr()

	OL_ChapterController:reqChapterRewardStatus()
	OL_ReportController:reqGetTjCollectInfo()
end

function OLegendBattleMainView:refreshRedPt()
	local count = OL_ChapterController:getChapterRedPtCount()
	self.ui.m_questRedPt:setVisible(count>0)

	local tjCount = OL_ReportController:getTjRedPtCount()
	self.ui.m_logRedPt:setVisible(tjCount>0)
end

return OLegendBattleMainView