-- @Author:fenghaibin 
-- @Date: 2022-07-05
-- @Description: 不稳定智慧商店layer

local PropRecyclingFurnace = class("PropRecyclingFurnace", function() 
    return cc.Layer:create() 
end)

local FurnaceItemCell = class("FurnaceItemCell", cc.Layer)
local PropRecycCtl = require("game.activity.PropRecycling.PropRecyclingController").getInstance()

function PropRecyclingFurnace:ctor(param)
   
end

function PropRecyclingFurnace:create(param)
    local view = PropRecyclingFurnace.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PropRecyclingFurnace.ccbi",0,param.viewSize,true,{"onButtonSelete","onClickHelp"})
	view:initView(param)
    return view 
end 
function PropRecyclingFurnace:initView(param)
--     self:initTableView()
--     self.shopCtl = Drequire("game.shop.ShopMallController").new(132)
--    -- self:refreshView(param)
    self.festivalCtl = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
    
    self.m_maxLen = PropRecycCtl:getsmeltNumMax()
    self.m_waitingItems =  {}
    self.m_meltingItem =  nil
    self.ui.m_pLabelTTF12:setString(getLang("52802806"))
     
   
  --  self:refreshView({})
    --self:initTableView()

    self.ui.m_pLabelScore:setString("0")
--    local scoreEffect =  self:initSpine("scoreEffect.json","sk_scoreEffect.atlas","animation",self.ui.m_pNodeScore)
--     if scoreEffect then
--    --     scoreEffect:setScaleX(1.3)
--     else 
--         m_pSprite20:setViewSize(true)
--     end 
     self.nowScore = 0 
     self.meltingEffect =  self:initSpine("meltingEffect.json","sk_meltingEffect.atlas","animation",self.ui.m_pNodeMeltingSpine)
    if self.meltingEffect then
        self.meltingEffect:setVisible(false)
    end 
   
     
    self.meltingFire =  self:initSpine("melting_fire.json","sk_melting_fire.atlas","animation",self.ui.m_pNodeFireSpine)
  
end

function PropRecyclingFurnace:getDataBack( )
   
end

function PropRecyclingFurnace:initSpine(jsonName,atlasName,action,pNode,isCycle)
    
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath ..jsonName
    local atlas = dpath .. atlasName
     
    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
			if isCycle ~= nil then 
                animationObj:setAnimation(0,action , isCycle)
            else 
                animationObj:setAnimation(0,action , true)
            end 
            if pNode then 
                pNode:addChild(animationObj) 
            end 
             
          return    animationObj  
        end
    end

    return nil 
end 
function PropRecyclingFurnace:onButtonSelete()
    if  (not self.m_meltingItem ) and self.endTime  > getTimeStamp() then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        local bag =  Drequire("game.activity.PropRecycling.PropRecyclingBag"):create()
        PopupViewController:addPopupInView(bag)
    end
end 
function PropRecyclingFurnace:onEnter()
    gNotifierCenter:listen("updateFurnaceData", self.refreshView, self)
    PropRecycCtl:requestData()
end 


function PropRecyclingFurnace:onExit()
   	gNotifierCenter:ignore("updateFurnaceData", self.refreshView, self)
    self:closeSchedule()
end 



function PropRecyclingFurnace:closeSchedule()
	-- body
	if self.v_scheduleId then
		self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
		self.v_scheduleId = nil
	end
end


function PropRecyclingFurnace:updateTime(dt)
 
	self.m_leftTime = self.m_leftTime or 0
	if self.m_leftTime > 0 then
		self.m_leftTime = self.m_leftTime - dt
		self.ui.m_lbTime:setString(getLang('52802909', CC_SECTOA(self.m_leftTime)))
	end
	if self.m_leftTime <= 0 then
			local now = getTimeStamp()
			
			if now < self.endTime then -- 进行中
				self.m_leftTime = self.endTime - now
				--self.ui.m_lbTime:setString(CC_SECTOA(self.m_leftTime))
			elseif self.endTime <= now then -- 已结束
				self.ui.m_lbTime:setString(getLang("4249604"))
				self:closeSchedule()
			else -- 未开始或者没有数据
				local langId = self.date or "4249603"
				self.ui.m_lbTime:setString(getLang(langId))
				self:closeSchedule()
			end
	end

    self:updateFireTime(dt)
end

function PropRecyclingFurnace:updateFireTime(dt)
    
    if not self.isUpdateFire then 
        return 
    end 
    dt = dt or 0
    if self.fireTime > 0 then
		self.fireTime = self.fireTime - dt
        
        self.fireTime = math.max(0,self.fireTime)
        self.ui.m_pLabelTime:setString(CC_SECTOA(self.fireTime))
        if self.FireCell then 
            local dNUm = math.floor(dt * 1000 / PropRecycCtl:getConstTime()) 
            self.FireCell:updateNum(dNUm)
        end 
    else 
         self.ui.m_pLabelTime:setString(CC_SECTOA(0))
         PropRecycCtl:requestData()
         self.isUpdateFire = false 
	end
end 

function PropRecyclingFurnace:updateScoreAction()
     if self.nowScore  ~=  PropRecycCtl.m_score then 
         self.ui.m_pNodeScroe1:stopAllActions()
         self.ui.m_pNodeScroe1:removeAllChildren()
         self.nowScore  = PropRecycCtl.m_score
         local effect1 =  self:initSpine("scoreEffect1.json","sk_scoreEffect1.atlas","animation",self.ui.m_pLabelScore,false)
         effect1:setPosition(ccp(20,10))
     end 
    
     
end 
function PropRecyclingFurnace:refreshView(param)
	 
    self.isUpdateFire = true 

     

    self.activityObj = ActivityController:call("getActObj", PropRecycCtl:getActivityId())
    self.endTime = PropRecycCtl:getAddItemEndTime()


    local dNum = self.m_maxLen - #PropRecycCtl.m_selectItems
    self.m_waitingItems = {}
   
    if self.meltingEffect then
        self.meltingEffect:setVisible(false)
    end 
    
 --   if   then 
    if  self.endTime  < getTimeStamp() then 
        self.ui.m_pLabelTime:setString(CC_SECTOA(0))
        self.ui.m_lbTime:setString(getLang("4249604"))
        self.ui.m_pNodeList:setVisible(false)
        self.ui.m_pSpriteAdd:setVisible(false)

        if  self.m_tableView then 
            self.m_tableView:reloadData()
        end 
        return 
    end 
    self.ui.m_pNodeList:setVisible(#PropRecycCtl.m_selectItems > 0)
    self.ui.m_pSpriteAdd:setVisible(#PropRecycCtl.m_selectItems <= 0)
     

     local production =  ((60 * 60 * 1000) / PropRecycCtl:getConstTime())  /  PropRecycCtl:getScore() --每小时产量 燃烧速度是毫秒
     local production1 = "0.0"
     if #PropRecycCtl.m_selectItems ~= 0 then
         local p = tonumber(production) or 0
         if p >= 1000 then
             production1 = CC_ITOA_K(p)
         else
             production1 = string.format("%.1f", p)
         end
     end
     self.ui.m_pLabelProduction:setString(getLang("52802820",production1))

    if  #PropRecycCtl.m_selectItems == 0 then 
        self.m_meltingItem = nil 
        dNum = self.m_maxLen  - 1 
    elseif #PropRecycCtl.m_selectItems == 1 then 
        self.m_meltingItem = PropRecycCtl.m_selectItems[1]
    end 
    
    if #PropRecycCtl.m_selectItems >1 then 
          self.m_meltingItem = PropRecycCtl.m_selectItems[1]
        for index = 2, #PropRecycCtl.m_selectItems  do
            self.m_waitingItems[#self.m_waitingItems + 1] = PropRecycCtl.m_selectItems[index]
        end 
    end 
  
    for index = 1,dNum do 
        local data = {}
        data.isNone = true
        table.insert(self.m_waitingItems,data)
    end 
     
     self.ui.m_pNodeFirst:removeAllChildren()
      
     if self.m_meltingItem then 
        self.FireCell = FurnaceItemCell:create(self) --默认为0
       
        self.FireCell:refreshCell(self.m_meltingItem)
        self.FireCell:setPosition(ccp(-60,-53.5))
         self.FireCell:setFirstItem()
        self.ui.m_pNodeFirst:addChild(self.FireCell)
        self.ui.m_pNodeTime:setVisible(true)

        self.fireTime = PropRecycCtl:getAllConstTime(self.m_meltingItem.num)

        if self.meltingEffect then
            self.meltingEffect:setVisible(true)
        end 
     else 
         self.ui.m_pNodeTime:setVisible(false)
         self.fireTime = 0
         self.FireCell = nil 
         self.isUpdateFire = false 
     end 
     
     self:initTableView()
     self.m_tableView:reloadData()

  
  
   if not self.v_scheduleId and  self.endTime > getTimeStamp() then
        self.m_leftTime = 0
		self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false)
		self:updateTime()
   else 
    
    if self.endTime < getTimeStamp() then 
        self.ui.m_lbTime:setString(getLang("4249604"))
    end 
    self.ui.m_pLabelTime:setString(CC_SECTOA(0))
   end
    
    self:updateScoreAction()
    self.ui.m_pLabelScore:setString(PropRecycCtl.m_score)
  
end

function PropRecyclingFurnace:onClickHelp()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local str = GlobalDataCtr.checkIsGreenServer() and getLang("52803119") or getLang("52802887")
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(str,{title = getLang("108730")})
	PopupViewController:addPopupView(view)
end

function PropRecyclingFurnace:initTableView()
    if not self.m_tableView then

        local  cellNum  =  self.m_maxLen - 1
        local size = self.ui.m_pNodeList:getContentSize()
        local width   = cellNum *  130
        self.ui.m_pNodeList:setContentSize(cc.size(width,size.height))

        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(
            function(tab, idx)
                return self:cellSizeForTable(tab, idx)
            end,
            cc.TABLECELL_SIZE_FOR_INDEX
        )
        self.m_tableView:registerScriptHandler(
            function(tab, idx)
                return self:tableCellAtIndex(tab, idx)
            end,
            cc.TABLECELL_SIZE_AT_INDEX
        )
        self.m_tableView:registerScriptHandler(
            function(tab)
                return self:numberOfCellsInTableView(tab)
            end,
            cc.NUMBER_OF_CELLS_IN_TABLEVIEW
        )
        self.ui.m_pNodeList:addChild(self.m_tableView)
    end
  
end

function PropRecyclingFurnace:onShow()
end 

function PropRecyclingFurnace:onHide()
end 
function PropRecyclingFurnace:cellSizeForTable(tab, idx)
    return 130, 120
end

function PropRecyclingFurnace:tableCellAtIndex(tab, idx)
    if idx >= #self.m_waitingItems then
        return
    end

    local luaIndex = idx + 1

    local itemData = self.m_waitingItems[luaIndex]

    local cell = tab:dequeueCell()

    if not cell then
        cell = FurnaceItemCell:create(self,self.ui.m_pNodeList) --默认为0
    end

    cell:refreshCell(itemData)
    cell:setConstTime(itemData)
    return cell
end

function PropRecyclingFurnace:numberOfCellsInTableView()
    return #self.m_waitingItems
end





function FurnaceItemCell:create(parent,parent1)
    local view = FurnaceItemCell:new()
    utils.getExtendClass("Template_ui"):create(view, "FurnaceItemCell.ccbi", 0, nil, true,  {"onControlClean"})
    if view:initView(parent,parent1) then
        return view
    end

    return nil
end

function FurnaceItemCell:refreshCell(params)
    -- self.ui.m_pNodeNum:setVisible(true)
     self.params = params
      
    self.ui.m_pSpriteAdd:setVisible(params.isNone)
    self.ui.m_pNodeNum:setVisible(not params.isNone)
    self.ui.m_pControlButtonClean:setVisible(not params.isNone)
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_pNodeKuang:removeAllChildren()
     if not params.isNone then 
        
        CCCommonUtilsForLua:createGoodsIcon(tonumber(self.params.itemId), self.ui.m_picNode, CCSizeMake(92, 92))
        self.ui.m_numLabel:setString(self.params.num) 
        self.ui.m_pSpriteAdd:setVisible(false)
        -- local  kuang =   self:initSpine("melting_kuang.json","sk_melting_kuang.atlas","animation",self.ui.m_pNodeKuang)
        -- kuang:setScale(0.85)
        -- kuang:setPositionY(4)
    end 
    
    self.ui.m_pNodeTime:setVisible(false)
end

function FurnaceItemCell:setFirstItem()
    self.ui.itmeBg:setVisible(false)
    self.ui.m_picBG:setVisible(false)
    self.ui.itmeBg1:setVisible(false)
    self.ui.m_pControlButtonClean:setVisible(false)
    self.ui.m_picNode:setScale(0.8)
    if self.ui.m_picNode:getChildByTag(100) then 
         self.ui.m_picNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
    end 
    self.ui.m_pNodeKuang:removeAllChildren()
end 

function FurnaceItemCell:setConstTime(params)
    if not params.isNone then
        self.ui.m_pNodeTime:setVisible(true)
        local time =  format_time(PropRecycCtl:getAllConstTime(params.num)) 
        self.ui.m_pLabelTime:setString(time)
    end 
end 

function FurnaceItemCell:updateNum(num)
    self.params.num = self.params.num -  num
    self.ui.m_numLabel:setString(self.params.num)

    if self.params.num <= 0 then 
        return true
    end 

    return false 
end 
function FurnaceItemCell:initTouchHandle()
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end 
function FurnaceItemCell:initView(parent,parent1)
    self:initTouchHandle()
    self.parent = parent
    self.parent1 = parent1
    return true
end

function FurnaceItemCell:onTouchBegan(x, y) 
    
    if  not self.parent:isVisible() then 
        return false
    end 

    if self.parent1 and  (not self.parent1:isVisible()) then 
        return false
    end 
    if (isTouchInside(self.ui.itmeBg, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function FurnaceItemCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    -- if not self.params.isNone then
    --    return
    -- end  
    if (isTouchInside(self.ui.m_pControlButtonClean, x, y)) then
		
    else 
          
        if  PropRecycCtl:getAddItemEndTime()  > getTimeStamp() then
            SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm) 
            local bag =  Drequire("game.activity.PropRecycling.PropRecyclingBag"):create()
            PopupViewController:addPopupInView(bag)
        end  

           
	end
     
    --这里走协议不需要包装方法
  
    --这里打开 背包 

end


function FurnaceItemCell:initSpine(jsonName,atlasName,action,pNode)
    
    local utils = cc.FileUtils:getInstance()
    local wpath = utils:getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath ..jsonName
    local atlas = dpath .. atlasName
     
    if cc.FileUtils:getInstance():isFileExist(json) == true and cc.FileUtils:getInstance():isFileExist(atlas) == true then 
        local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if animationObj then 
            animationObj:setToSetupPose()
            animationObj:setAnimation(0,action , true)--初始状态都是待机
            if pNode then 
                pNode:addChild(animationObj) 
            end 
             
          return    animationObj  
        end
    end

    return nil 
end 

function FurnaceItemCell:onControlClean()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm) 
    local callBack = function(  )
        PropRecycCtl:requestSmeltCancel(tostring(self.params.itemId))
    end 
    local bag =  Drequire("game.activity.PropRecycling.PropRecyclingCancelConfirm"):create(self.params,callBack)
    PopupViewController:addPopupView(bag)
end
 
return PropRecyclingFurnace