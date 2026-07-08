

local BuildingUnlockFeatureView = class("BuildingUnlockFeatureView", function  (  )
    return PopupBaseView:call("create")
end)

local CELLS_PER_ROW = 3
local ICON_WIDHT = 80
local NODE_WIDTH = 120
local AREA_MIN_SIZE = cc.size(360,150)
local AREA_MAX_SIZE = cc.size(360,180)

local BuildingUnlockFeatureCell = class("BuildingUnlockFeatureCell", cc.Layer)

function BuildingUnlockFeatureView:ctor(  )
    self.m_id = id
end



function BuildingUnlockFeatureView:create( data,specialBuildingUnlock,funData,guideId)
     CCLoadSprite:call("doResourceByCommonIndex", 502, true,false)
     CCLoadSprite:call("doResourceByCommonIndex", 201, true,false)

    local ret = BuildingUnlockFeatureView.new()
    Drequire("game.CommonPopup.BuildingUnlockFeatureView_ui"):create(ret, 5)
    if ret:initView(data,specialBuildingUnlock,funData,guideId) == false then
        ret = nil
    end
    return ret
end

function BuildingUnlockFeatureView:loadResource()
    CCLoadSprite:call("doResourceByCommonIndex", 8,   true, false)
    CCLoadSprite:call("doResourceByCommonIndex", 7,   true, false)
    CCLoadSprite:call("doResourceByCommonIndex", 504, true, false)
    CCLoadSprite:call("doResourceByCommonIndex", 105, true, false)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true, false)
    CCLoadSprite:call("doResourceByCommonIndex", 509, true, false)
    CCLoadSprite:call("loadDynamicResourceByName", DynamicResource.DRAGON_CAVE)
    CCLoadSprite:call("loadDynamicResourceByName", DynamicResource.NewHero)
    CCLoadSprite:call("loadDynamicResourceByName", DynamicResource.DIY_MASS_FACE)

    -- 技能图标
    CCLoadSprite:call("loadDynamicResourceByType", CCLoadSpriteType.CCLoadSpriteType_SCIENCE)
	-- CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	-- CCLoadSprite:call("loadDynamicResourceByName", "newHero")
	CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    CCLoadSprite:call("loadDynamicResourceByName", "AngelArmy_face")
    CCLoadSprite:call("loadDynamicResourceByName", "BattleView_face")

    CCLoadSprite:call("loadDynamicResourceByName", "newMarch_skill")
	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_body")
	CCLoadSprite:call("loadDynamicResourceByName", "newMarch_head")
end

function BuildingUnlockFeatureView:initView(data,specialBuildingUnlock,funData,guideId)
    self:loadResource()
    self:call("setModelLayerOpacity", 0)
    self.m_data = data
    self.m_funData = funData
    self.m_guideId = guideId
    self.m_specialBuildingUnlock = specialBuildingUnlock
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end

    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    --self:setSwallowsTouches(true)

    self.ui.m_bg02:setVisible(false)
    self.ui.m_bg01:setVisible(false)
    self.ui.m_pLabelLevel:setString(getLang("53110222"))
    self:showView()

    return true
end



function BuildingUnlockFeatureView:onTouchBegan( x, y )
	-- if isTouchInside(self.ui.m_nodeContent, x, y) then
	-- 	return false
	-- end
	return true
end

function BuildingUnlockFeatureView:onTouchEnded( x, y )
	
	self:onCloseBtnClick()
end

function BuildingUnlockFeatureView:onCloseBtnClick(  )

    
    
end

function BuildingUnlockFeatureView:getSpecialBuildIconNode(v)
    
    local node = BuildingUnlockFeatureCell:create(v.pic..".png",getLang(v.name),1)

    return node
end
--针对建筑的解锁提示
function BuildingUnlockFeatureView:getBuildIconNode(upBuildingId,data)
     
  

    local iconPath = ""
    local contryResType = GlobalData:call("shared"):getProperty("contryResType")
    local scale = 1

    if FUN_BUILD_MAIN == upBuildingId then --升级的建筑为主堡

      local name = CCCommonUtilsForLua:call("getPropById", data, "pic")
      iconPath = name.."_" .. contryResType..".png";
      
    elseif FUN_BUILD_BARRACK1 == upBuildingId 
        or FUN_BUILD_BARRACK2 == upBuildingId 
        or FUN_BUILD_BARRACK3 == upBuildingId 
        or FUN_BUILD_BARRACK4 == upBuildingId then --升级的建筑为城市
       iconPath =ArmyController:call("getInstance"):call("getArmyIconById",data)
       scale = 1.5
    else 
        iconPath = CCCommonUtilsForLua:call("getIcon", tostring(data))
    end
    
    local nameStr = CCCommonUtilsForLua:call("getNameById", data)
    local node = BuildingUnlockFeatureCell:create(iconPath,nameStr,scale)
    -- local icon = CCLoadSprite:call("createSprite", iconPath)
    -- local scale =  ICON_WIDHT  / icon:getContentSize().height
    -- icon:setScale(scale)
    
    -- --CCCommonUtilsForLua:setSpriteMaxSize(icon, ICON_WIDHT, true)
    -- node:addChild(icon)
     
    --
    -- local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=120, height=20}, 18, 8)
	-- labelName:setAnchorPoint(cc.p(0.5, 0.5))
    -- labelName:setPositionY(-60)
	-- node:addChild(labelName)

    return node
end

--针对功能的解锁提示
function BuildingUnlockFeatureView:getFunIconNode(data)
    
    -- local node = cc.Node:create()

    -- local icon = CCLoadSprite:call("createSprite", data[4]..".png")
    -- CCCommonUtilsForLua:setSpriteMaxSize(icon, ICON_WIDHT, true)
    -- node:addChild(icon)
     
    -- local nameStr =  getLang(data[5])
    -- local labelName = cc.Marquee:createEasy(nameStr, {x=0, y=0, width=120, height=20}, 18, 8)
	-- labelName:setAnchorPoint(cc.p(0.5, 0.5))
    -- labelName:setPositionY(-60)
	-- node:addChild(labelName)

    local node = BuildingUnlockFeatureCell:create(data[4]..".png",getLang(data[5]),1)

    return node

end

function BuildingUnlockFeatureView:showView()
     
     local icons =  {}
      --  --针对建筑的解锁提示
     for _,v in pairs(self.m_funData or {}) do
        local iconNode = self:getFunIconNode(v)
        if iconNode then
            icons[#icons+1] = iconNode
        end
     end

     
    if self.m_data then
        for _,v in pairs(self.m_data.unlockItems or {}) do
            local iconNode = self:getBuildIconNode(self.m_data.upBuildingId,v)
            if iconNode then
            icons[#icons+1] = iconNode
            end
        end
    end
  
     --针对特殊建筑的解锁提示
     for _,v in pairs(self.m_specialBuildingUnlock or {}) do
        local iconNode = self:getSpecialBuildIconNode(v)
        if iconNode then
          icons[#icons+1] = iconNode
        end
     end
     
    local iconSprNum = #icons

    self.ui.m_bg02:setVisible(iconSprNum <= 3)
    self.ui.m_bg01:setVisible(iconSprNum > 3)

    self:setView(icons,iconSprNum)
end


function BuildingUnlockFeatureView:getGapWidth(areaSize,num)
     local gapWidth = (areaSize.width - NODE_WIDTH * num) / (num - 1)
     return gapWidth
end 

function BuildingUnlockFeatureView:onControlButton17()
    if self.m_funData then --这里飞动画
         UiCompoentControoller.openLockAction(self.m_funData)
    end 

    if self.m_guideId then --这里要需要弹框
        LuaScriptGuideController:getInstance():push(self.m_guideId)
    end 
    self:call("closeSelf") 
end 
function BuildingUnlockFeatureView:setView(icons,iconSprNum)

    local areaSize = AREA_MIN_SIZE
    if iconSprNum > 3 then
        areaSize = AREA_MAX_SIZE
    end
    -- 计算需要的总行数
   
     
    if iconSprNum == 1 then --只有一个图标
       self.ui.m_pNodeItem2:addChild(icons[1])
    elseif iconSprNum == 2 then --2个或3个图标
          self.ui.m_pNodeItem1:addChild(icons[1])
        self.ui.m_pNodeItem3:addChild(icons[2])
    elseif iconSprNum == 3 then
         self.ui.m_pNodeItem4:addChild(icons[1])
         self.ui.m_pNodeItem5:addChild(icons[2])
         self.ui.m_pNodeItem6:addChild(icons[3])
    --    for i = 1, iconSprNum do
    --      self.ui["m_pNodeItem"..i]:addChild(icons[i])
    --    end
    else --大于3的情况 
        
        for idx = 1, iconSprNum do
            if idx <= 6 then 
                 self.ui["m_pNodeM"..i]:addChild(icons[idx])
            end 
           
       end
    end
end 

function BuildingUnlockFeatureCell:create(pngName,name,scale)
    local view = BuildingUnlockFeatureCell:new()
    utils.getExtendClass("Template_ui"):create(view, "BuildingUnlockFeatureCell.ccbi", 0, nil, true,nil)
    if view:initView(pngName,name,scale) then
        return view
    end

    return nil
end

function BuildingUnlockFeatureCell:initView(pngName,name,scale)
   local icon = CCLoadSprite:call("createSprite", pngName)
   local iconHeight = icon:getContentSize().height
   scale = scale or 1
   if iconHeight > ICON_WIDHT then
      icon:setScale(ICON_WIDHT  /  iconHeight * scale)
   end
   self.ui.m_pMarqueeName:setString(name)
   self.ui.m_pNodeIcon:addChild(icon)
   return true
end
return BuildingUnlockFeatureView
