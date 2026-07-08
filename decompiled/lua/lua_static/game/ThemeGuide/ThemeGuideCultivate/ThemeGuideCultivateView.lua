-- @Author: yanwei
-- @Date: 2022-02-24 16:44:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-24 16:44:08
-- pve 战斗界面
local ThemeGuideCultivateView = class('ThemeGuideCultivateView', PopupBaseView)
local ThemeGuideCultivateAttribute = class('ThemeGuideCultivateAttribute', cc.Layer)
local ThemeGuideCultivateMaterial = class('ThemeGuideCultivateMaterial', cc.Node)

local ThemeGuideCultivateController = require("game.ThemeGuide.ThemeGuideCultivate.ThemeGuideCultivateController"):getInstance()
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local  ThemeGuideResController = require("game.ThemeGuide.ThemeGuideResCollection.ThemeGuideResController").getInstance()


function ThemeGuideCultivateView:create(id)
    local view = ThemeGuideCultivateView.new()
    
    CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuide_pve1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
    Drequire("game.ThemeGuide.ThemeGuideCultivate.ThemeGuideCultivateView_ui"):create(view, 1)

    if view:initView(id) then
        return view
    end
end

function ThemeGuideCultivateView:initView(id)
  
    -- self:updatePower()

    local  petId = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel","57691","para1") --52260973
    local rewardVisible = not string.isNilOrEmpty(petId)
    if rewardVisible then
        local control = NCPetController:getInstance()
        local petModel = control:getPetModel()
        local configModel = control:getConfigModel()
        local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')

        local baseConfig = configModel:getNightPetConfigById(petId)
        -- 宠物
        local aniNode = NCPetBaseInfo:getPetAnimation(baseConfig)
        aniNode:setScale(0.4)
        self.ui.m_pNodeSpine:addChild(aniNode)
    end
    -- 奖励预览、动画
    self.ui.m_pNodeSpine:setVisible(rewardVisible)
    self.ui.m_pNodeSpineBg:setVisible(rewardVisible)
    self.ui.m_btnRewardView:setVisible(rewardVisible)

    self.ui.m_pLabelPower:setString(getLang("684349")..": "..ThemeGuideCtl:getThemePower())

    self.isAction = false
   
    local function touchHandle(eventType, x, y )
		 
        if self.ui.m_nodeTip:isVisible() then
            -- body
            self.ui.m_nodeTip:stopAllActions()
            self.ui.m_nodeTip:setVisible(false)
        end

		if self.ui.touchLayer:isVisible() and  isTouchInside(self.ui.touchLayer, x, y)  then
			Dprint("touchHandle")
			if eventType == "began" then
				return true
			elseif eventType == "moved" then
			
			else
				
				--return true
			end
		end 
	end
	self.ui.touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.touchLayer:setTouchEnabled(true)
	self.ui.touchLayer:setSwallowsTouches(true)
    
    self:intoFirstCultivate(id)
    return true
end

function ThemeGuideCultivateView:getChoiceType()
    -- body
    
end
function ThemeGuideCultivateView:updateAddPowerByLevel(config,maxLevel)
    -- body
    if  tonumber(maxLevel)   ==  tonumber(config.level) then
        self.ui.m_pLabelAddPower:setString(getLang("684354")..config.power)
        self.ui.m_pLabelLevel:setString(getLang("684353")..config.level)
    else 
        local nextConfig  = ThemeGuideCultivateController:getProperty(config.type,tonumber(config.level) + 1)

        if nextConfig then
            self.ui.m_pLabelAddPower:setString(getLang("684354")..nextConfig.power)
        end
        self.ui.m_pLabelLevel:setString(getLang("684353")..config.level)
    end 
   
end

function ThemeGuideCultivateView:updatePower()
    -- body
    self.ui.m_pLabelPower:setString(getLang("684349")..": "..ThemeGuideCtl:getThemePower())
    
    
    if  not  self.isAction then
        self.ui.m_pLabelPower:stopAllActions()
        local action = cc.Sequence:create(cc.ScaleTo:create(0.1,1.2),cc.ScaleTo:create(0.1,1), cc.CallFunc:create(function ()
            self.isAction = false
        end))
        self.isAction = true
        self.ui.m_pLabelPower:runAction(action) 
    end 
end




function ThemeGuideCultivateView:updateMaterial(config,maxLevel)
    -- body
    
    self.ui.m_pNodeMaterial1:setVisible(false)
    self.ui.m_pNodeMaterial2:setVisible(false)
   if tonumber(config.level) == maxLevel then
    -- body
      self.ui.m_pControlButton20:setEnabled(false)
   else 
     local nextConfig  = ThemeGuideCultivateController:getProperty(config.type,tonumber(config.level) + 1)
    
    local  consumeTbl = string.split(nextConfig.consume,"|") 
    local nodeIndex = 1

    local callBack = function() 
     --   self:call("closeSelf")
       
        PopupViewController:call("goBackPopupView")
       -- PopupViewController:call("removeLastPopupView")
        gNotifierCenter:trigger("theme_jump_res")
    end 
    for k,v in pairs(consumeTbl) do
        -- body
        local consume = string.split(v,";")

        
        local attributeNode = ThemeGuideCultivateMaterial:create(consume[1],consume[2],callBack)
        self.ui["m_pNodeMaterial"..nodeIndex]:removeAllChildren()
        self.ui["m_pNodeMaterial"..nodeIndex]:addChild(attributeNode)
        self.ui["m_pNodeMaterial"..nodeIndex]:setVisible(true)
        nodeIndex  = nodeIndex +1 
    end

    self.ui.m_pControlButton20:setEnabled(true)
   end  
end


function ThemeGuideCultivateView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end 


function ThemeGuideCultivateView:runTipAction()
    -- 指示动画
	self.ui.m_nodeTip:setZOrder(12)
    self.ui.m_nodeTip:stopAllActions()
    self.ui.m_nodeTip:setVisible(true)
  
    local startX = 392
    local startY = 19
	self.ui.m_nodeTip:setPosition(ccp(startX, startY))
    local moveTo1 = cc.MoveTo:create(0.5, ccp(startX+5, startY-15))
    local moveTo2 = cc.MoveTo:create(0.5, ccp(startX, startY))
    local rpt = cc.RepeatForever:create(cc.Sequence:create(moveTo1, moveTo2))
    self.ui.m_nodeTip:runAction(rpt)
end

function ThemeGuideCultivateView:updateView()
   
   --  MSG_CULTIVATE_UPDATE 
   self.m_currType = 0

   local dufaultType = "1"
   self.attributeTbl = {}
   local index = 1
   local table =  ThemeGuideCultivateController:getCultivateData()
   for k,v in pairs(table) do 
       local attributeNode = ThemeGuideCultivateAttribute:create(v)
       self.attributeTbl[v.type] = {}
       self.attributeTbl[v.type].data = v 
       self.attributeTbl[v.type].node = attributeNode
       self.ui["m_pNodeAttribute"..index]:removeAllChildren()
       self.ui["m_pNodeAttribute"..index]:addChild(attributeNode)
      
    --    local level  = tonumber(v.level)
    --    local maxLevel =  tonumber(ThemeGuideCultivateController:getPropertyMaxLevel(v.type)) 
    --    if  level  ~= maxLevel then  -- 得到默认type
    --     -- body
    --        dufaultType = v.type
    --    end

       index = index + 1
   end 

   for k,v in pairs(table) do 

        local level  = tonumber(v.level)
        local maxLevel =  tonumber(ThemeGuideCultivateController:getPropertyMaxLevel(v.type)) 
        if  level  ~= maxLevel then  -- 得到默认type
        -- body
            dufaultType = v.type
            break;
        end

        index = index + 1
    end 

   self.m_currType =  dufaultType 

   self:updateByTouch(self.m_currType)
end


function ThemeGuideCultivateView:intoFirstCultivate(id)
       
      
    if ThemeGuideCtl:getCommonStorage(ThemeGuideCtl.StorageType.FirstCultivate,"",false) then 

        return 
    end 
   self.ui.touchLayer:setVisible(true)
   local param = {}
 -- {startGuideID = gotype_para[1],lastCallBack=function ()
   param.startGuideID = id or "52545723"
   param.buttonName = "190015"
   param.buttonCallBack = function()

     self.ui.m_nodeAni:removeAllChildren()
     self.ui.m_nodeAni:setVisible(false)
     self.ui.touchLayer:setVisible(false)
     self:runTipAction()
   end 
   self:playGuide(param)
   
   ThemeGuideCtl:setCommonStorage(ThemeGuideCtl.StorageType.FirstCultivate,"",true)
end 


function ThemeGuideCultivateView:playGuide(param)
	--m_nodeAni
    self.ui.m_nodeAni:setVisible(true)
    self.ui.m_nodeAni:removeAllChildren()
	self.juqingNode = Drequire("game.ThemeGuide.ThemeGuideJuqing"):create(self.ui.m_nodeAni:getContentSize())
    self.ui.m_nodeAni:addChild(self.juqingNode)
    --剧情播放是否完毕
   
    self.juqingNode:setPlayAni(param)

end 

function ThemeGuideCultivateView:updateByTouch(type)
   
   self.m_currType = type
   local data =  self.attributeTbl[type].data
   local config ,maxLevel  =  ThemeGuideCultivateController:getProperty(data.type,data.level)

  
    -- body
    self:updateMaterial(config,maxLevel)
   
   self:updateAddPowerByLevel(config,maxLevel)
   
   for k,v in pairs(self.attributeTbl)   do
    -- body
    local node = v.node 
    if v.data.type == type then
        -- body
        node:setUpdateSpriteVisible(true)
    else 
        node:setUpdateSpriteVisible(false)
    end
   end
end 

function ThemeGuideCultivateView:onRewardButton()
   
  --self:closeSelf()
    local view = Drequire("game.ThemeGuide.ThemeGuideCultivate.ThemeGuideCultivateReward"):create()
    PopupViewController:addPopupView(view)
end 
function ThemeGuideCultivateView:upLevel() --升级更新

    local table =  ThemeGuideCultivateController:getCultivateData()
    for k,v in pairs(table) do 
        if  self.m_currType == v.type then
            -- body
            self.attributeTbl[v.type].data = v
            break;
        end
    end 

    local data =  self.attributeTbl[self.m_currType].data
    local config ,maxLevel  =  ThemeGuideCultivateController:getProperty(data.type,data.level)
    self.attributeTbl[data.type].node:updateView(data)
    self:updateMaterial(config,maxLevel)
    self:updateAddPowerByLevel(config,maxLevel)

    for k, v in pairs(self.attributeTbl)  do
        -- body
         v.node:updateRedPoint()
    end
end

function ThemeGuideCultivateView:onEnter()

    gNotifierCenter:listen("MSG_CULTIVATE_UPDATE",self.updateView, self)
    gNotifierCenter:listen("MSG_CULTIVATE_TOUCH", self.updateByTouch, self)
    gNotifierCenter:listen("MSG_CULTIVATE_UP_LEVEL", self.upLevel, self)
    gNotifierCenter:listen(Events.ThemeGuideOnPower, self.updatePower, self)
    
end

function ThemeGuideCultivateView:onExit()
    -- body
    gNotifierCenter:ignore("MSG_CULTIVATE_UPDATE", self.updateView, self)
    gNotifierCenter:ignore("MSG_CULTIVATE_TOUCH", self.updateByTouch, self)
    gNotifierCenter:ignore("MSG_CULTIVATE_UP_LEVEL", self.upLevel, self)
    gNotifierCenter:ignore(Events.ThemeGuideOnPower, self.updatePower, self)

    self.ui.m_pLabelPower:stopAllActions()
end


function ThemeGuideCultivateView:onButtonLevel() --升级
    
    if self.ui.m_nodeTip:isVisible() then
        -- body
        self.ui.m_nodeTip:stopAllActions()
        self.ui.m_nodeTip:setVisible(false)
    end
    ThemeGuideCultivateController:requestCultivateUp(self.m_currType)
end 
----------------------------ThemeGuideCultivateAttribute-------------------------------------
function ThemeGuideCultivateAttribute:create(v)
	local view = ThemeGuideCultivateAttribute.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideCultivateAttribute.ccbi",0,nil,true,{})
	if view:initNode(v) then return view end
end

function ThemeGuideCultivateAttribute:initNode(v)
   
  
   self:updateView(v)
   self:ouRegisterTouchHandler()
   
   self:updateRedPoint()
   
   local m_pSpriteName =  self.config.icon.. ".png" 
   local picFrame = CCLoadSprite:call("getSF", m_pSpriteName)

   if picFrame then
    -- body
     self.ui.m_pSpriteItem:setSpriteFrame(picFrame)
   else 
     picFrame = CCLoadSprite:call("getSF",   "ytlds_shenji_pic".. v.type..".png")
     self.ui.m_pSpriteItem:setSpriteFrame(picFrame)
   end

   self.ui.m_pSpriteChoice:setVisible(false)

   
   return true
end


function ThemeGuideCultivateAttribute:updateRedPoint()
    
    
    if self:isMaxLevl() then
        -- body
      self.ui.m_redPoint:setVisible(false)
    else
        local nextConfig  = ThemeGuideCultivateController:getProperty(self.config.type,tonumber(self.config.level) + 1)
        
        if nextConfig then
            
            isVisible = true 
            local  consumeTbl = string.split(nextConfig.consume,"|") 
            for  key,vale  in pairs(consumeTbl) do --有一项不满足不显示
                local consume = string.split(vale,";")
                local toolInfo = ToolController:call("getToolInfoForLua", tonumber(consume[1]))
                local count = 0
                if toolInfo then
                    count = toolInfo:call("getCNT")
                end 
            
                if tonumber(count) < tonumber(consume[2]) then
                    
                    isVisible = false
                    break
                end
            end

            self.ui.m_redPoint:setVisible(isVisible)
        else 
            self.ui.m_redPoint:setVisible(false)
        end 
    end
end 
function ThemeGuideCultivateAttribute:updateView(v)
    -- body
    self.config = ThemeGuideCultivateController:getProperty(v.type,v.level)
    self.ui.m_pLabelName:setString(getLang(self.config.name))

    self.maxLevel = ThemeGuideCultivateController:getPropertyMaxLevel(v.type)
    
    local   levelStr  = ""
    if  self:isMaxLevl() then
        -- body
        levelStr = getLang("684356")
    else
        -- body
        levelStr  = getLang("115348",self.config.level)
    end
    self.ui.m_pLabelLevel:setString(levelStr)
  --  self:updateRedPoint()
end

function ThemeGuideCultivateAttribute:isMaxLevl()
    -- body
    return tonumber(self.config.level) == tonumber(self.maxLevel)
end

function ThemeGuideCultivateAttribute:setUpdateSpriteVisible(state)
    -- body

    if  self:isMaxLevl() then
        self.ui.m_pSpriteUpLevel:setVisible(false)
        self.ui.m_pSpriteChoice:setVisible(state)
        return 
    end 
    self.ui.m_pSpriteChoice:setVisible(state)
    self.ui.m_pSpriteUpLevel:setVisible(state)
end

function ThemeGuideCultivateAttribute:ouRegisterTouchHandler()
	-- body
	local function touchHandle(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(true)
end

function ThemeGuideCultivateAttribute:onTouchBegan(x, y)
    
   
    return    touchInside( self.ui.m_pSpriteItem, x, y) 
        -- body 
end 

function ThemeGuideCultivateAttribute:onTouchMoved(x, y)

end 

function ThemeGuideCultivateAttribute:onTouchEnded(x, y)
    Dprint("@@@onTouchEnded")
    gNotifierCenter:trigger("MSG_CULTIVATE_TOUCH",self.config.type)
end 
----------------------------ThemeGuideCultivateMaterial-------------------------------------
function ThemeGuideCultivateMaterial:create(itemId,num,callBack)
	local view = ThemeGuideCultivateMaterial.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideCultivateMaterial.ccbi",0,nil,true,{"onControlButtonAdd"})
	if view:initNode(itemId,num,callBack) then return view end
end

function ThemeGuideCultivateMaterial:initNode(itemId,num,callBack)
    
    --self.ui.m_pSpriteItem
    self.itemId = itemId
    self.num = num
    self.callBack = callBack
    local spr = CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.itemId) ,self.ui.m_pSpriteItem, CCSize(64, 64))
    self.ui.m_pSpriteItem:removeChildByTag(GOODS_BG_TAG)
    self:updateItemLable()
    
    return true
end

function ThemeGuideCultivateMaterial:updateItemLable()
  
    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.itemId))
    local count = 0
    if toolInfo then
         count = toolInfo:call("getCNT")
    end 

    if tonumber(count) <  tonumber(self.num) then
        -- body
        self.ui.m_pLabelBagNumber:setColor(cc.c3b(255,0,0))
    else 
        self.ui.m_pLabelBagNumber:setColor(cc.c3b(255,255,255))
    end
    self.ui.m_pLabelBagNumber:setString(""..count)
    self.ui.m_pLabelItemNum:setString("/"..self.num)
end 


function ThemeGuideCultivateMaterial:onControlButtonAdd() --跳转挖矿
  --Dprint("buttonId")
  --  self.itemId
   local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.itemId)

   if view then
    -- body
    PopupViewController:call("addPopupView", view)
   else
    -- body
    if self.callBack then 
        self.callBack()
    end 
   end
 


end 

function ThemeGuideCultivateMaterial:onEnter()
   
end

function ThemeGuideCultivateMaterial:onExit()
    -- body

end

return ThemeGuideCultivateView