
--新服金币转盘
local ShopMallController = require("game.shop.ShopMallController")
local NewServerRotateView = class("NewServerRotateView", function()
        return PopupBaseView:create()
    end)

function NewServerRotateView:ctor()
    self.ctrl = require("game.activity.NewServerRotate.NewServerRotateCtr"):getInstance()
   
    self.cellArray={{},{}}
    self.m_spinRoulette={}
end

function NewServerRotateView:create(data)
    local view = NewServerRotateView.new()
     CCLoadSprite:call("loadDynamicResourceByName", "57644_face")
  
     local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.NewServerRotate.NewServerRotateView_ui"
	local height = GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")

    -- Drequire("game.activity.NewServerRotate.NewServerRotateView_ui"):create(view, 1)
    if view:initView(data) then return view end
end
function NewServerRotateView:initView(data)
  
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.ctrl.m_actId, "name")
    self.ui.m_titleTxt:setString(getLang(name))
    self.helpStr =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.ctrl.m_actId, "help")
    self.ctrl:reqData()
    return true
end

function NewServerRotateView:onCleanup()
	
end 

function NewServerRotateView:refreshUI()
    --积分进度宝箱
    self:refreshScoreBox()

    --刷新转盘中间宝箱
    local isCanReward= self.ctrl.leftBoxNum > 0 and  self.ctrl.localPackLeft > 0
    self:setGray(self.ui.m_nodeCenter,not isCanReward)
    self.ui.m_btnBox:setEnabled(isCanReward)
    self.ui.m_leftBoxNum:setString(getLang("660004")..getLang("105546")..(self.ctrl.localPackLeft or 0))
    --按钮
    self.ui.m_lbOne:setString(self.ctrl.goldBaseCost )
    self.ui.m_lbTen:setString(self.ctrl.goldTenCost)
   
    local num = getToolCount(self.ctrl.ticketId)
    self.ui.m_btnOne:setEnabled(true)
    self.ui.m_btnTen:setEnabled(true)
    self.ui.m_lbFree:setVisible(self.ctrl.leftFreeNum > 0 )
    self.ui.m_nodeGold:setVisible(self.ctrl.leftFreeNum <= 0 )
   
    --免费倒计时
    if self.ctrl.leftFreeNum == 0 then
        --倒计时
        if self.ctrl.nextFreeTime > getTimeStamp() and not self.entry then
            --开启倒计时
          
                self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                    self:updateFreeTime(dt)
                end, 1, false))
                self:updateFreeTime(0)
            
        end
    end
   self:refreshTicketNum()
end
function NewServerRotateView:refreshTicketNum()
      --道具数量
    local num = getToolCount(self.ctrl.ticketId)
    self.ui.m_lbItemNum:setString(num)
end
function NewServerRotateView:refreshScoreBox()
     --积分统计
     local scoreData = self.ctrl.scoreData 
     if scoreData then
         local parent = self.ui.m_nodePro
          local progressBarSize = parent:getContentSize()
          local viewWidth = progressBarSize.width
         
           local progressView =
              createACommonProgressView(
              scoreData,
              self.ctrl.score,
              function(one)
                 self.ctrl:reqReward(2,one.index,one.target)
              end,
              viewWidth
          )
          if  progressView then
              parent:removeAllChildren()
              progressView:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
              parent:addChild(progressView)
          end
      end
end

function NewServerRotateView:refreshWheel( ... )
    --刷新转盘
    if table.isNilOrEmpty( self.ctrl.wheelData)then
       return
    end
  
   local cellPath = Drequire('game.activity.NewServerRotate.NewServerRotateCell')
   local ccbi = {"NewServerRotateCell","NewServerRotateCellIn"}
   local R = {265,140}
   local scale = {0.9,0.7}
 
   for i=1,2 do
        local wheelData = self.ctrl.wheelData[i]
        if not table.isNilOrEmpty( wheelData) then
            local r =  R[i]
            local totalNum = #wheelData
            --self.ui["m_nodeWheel"..i]:removeAllChildren()
            self.ui["m_nodeWheel"..i]:setRotation(0)
            for j,v in ipairs(wheelData) do
                local cell = cellPath:create(ccbi[i])
                cell:refreshCell(v, j)
                --cell:setScale(scale[i])
                self.ui["m_nodeWheel"..i]:addChild(cell)
                --位置
                local angle = (360 / totalNum) * ( j - 1) * math.pi / 180
                local x = math.sin(angle) * r
                local y = math.cos(angle) *  r
                cell:setPosition(ccp(x,y))
                 
                table.insert( self.cellArray[i],cell)
                if i == 2 then
                    local numAngle = (360 / totalNum) * ( j - 1) 
                    cell:setRotation(numAngle)
                    cell:setRotationFunc(numAngle)
                end
               
            end
            local spinRoulette = Drequire("game.activity.NewServerRotate.NewServerSpinRoulette"):create({
                rouletteCenter =  self.ui["m_nodeWheel"..i],
                touchNode = self.ui.m_nodeTouch,
                cellArr = self.cellArray[i],
                spinDirection = i == 1 and 1 or -1 ,
                spinType = i,
            })
            self.ui["m_nodeWheel"..i]:addChild(spinRoulette)
            self.m_spinRoulette[i] = spinRoulette
            
        end
    end
    --按钮上消耗的道具
    local itemData = {type = 0,itemId = self.ctrl.ticketId}
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_nodeItem, 50, nil, nil, nil, true)
    self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", self.ctrl.ticketId, "icon")
    local spr1 = CCLoadSprite:createSprite(pic..".png")
    local spr2 = CCLoadSprite:createSprite(pic..".png")
    spr1:setScale(0.4)
    spr2:setScale(0.4)
    self.ui.m_nodeItemOne:addChild(spr1)
    self.ui.m_nodeItemTen:addChild(spr2)
  
    local itemCenter = {type = 0,itemId = "200367"}
    LibaoCommonFunc.createItemInfoShow(itemCenter, self.ui.m_nodeCenter, 100, nil, nil, nil, true)
    self.ui.m_nodeCenter:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self:refreshUI()
end
function NewServerRotateView:setGray( node ,isGray)
    -- body
      local spritebg =node:getChildByTag(GOODS_BG_TAG)
      local spriteicon =node:getChildByTag(GOODS_ICON_TAG)
      if spritebg then
         CCCommonUtilsForLua:call("setSpriteGray", spritebg, isGray)
      end

      if spriteicon then
          CCCommonUtilsForLua:call("setSpriteGray", spriteicon, isGray)
      end
end

function NewServerRotateView:clickLottery(type)
    --判断道具是否够用
    if type == 1 and self.ctrl.leftFreeNum == 0 or type == 2 then
        local num = getToolCount(self.ctrl.ticketId)
        local cost = type == 1 and  self.ctrl.goldBaseCost or self.ctrl.goldTenCost
        if num < cost then
           -- LuaController:flyHint("", "", getLang("102198")) --道具不足
           
			ShopMallController.showBuyTicketView(15)
            return
        end
    end
   
    local successCallBack = function (i)
        local indexs =  self.ctrl:getResultIndex()
       
        local count = 0
        for i=1,2 do
            self.m_spinRoulette[i]:stopSpinWithRwdIndex(indexs[i],function()
                --弹奖励
            count = count +1
            if count == 2 then
                utils.flyRewardAfterPushed( self.ctrl.resultData, false )
                self:refreshUI() 
            end 
           
            end, false)
        end
    end
    for i=1,2 do
       if  self.m_spinRoulette[i] then
           self.m_spinRoulette[i]:startSpin() 
       end
    end
    self.ui.m_btnOne:setEnabled(false)
    self.ui.m_btnTen:setEnabled(false)
    self.ctrl:reqLottery(type,function ()
        successCallBack()
    end)
end

function NewServerRotateView:onClickBtnBox()
    self.ui.m_btnBox:setEnabled(false)
    self.ctrl:reqReward(1)
end

function NewServerRotateView:onClickBtnTip()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.helpStr))
	PopupViewController:addPopupView(view)
end
function NewServerRotateView:onClickBtnOne()
   self:clickLottery(1)
end

function NewServerRotateView:onClickBtnTen()
   self:clickLottery(2)
end
function NewServerRotateView:onClickRate()
    local params = {}
    params.title = getLang('101553')
    params.rwdData = {}
    for i,v in ipairs(self.ctrl.wheelData) do
        for j,info in ipairs(v) do
            table.insert( params.rwdData,info)
        end
      
    end
   
    local view = Drequire("game.CommonPopup.commonMultiLevelRate.commonMultiLevelRateView"):create({params})
    PopupViewController:addPopupView(view)
end
function NewServerRotateView:onClickBtnRank()
    local view = Drequire("game.activity.NewServerRotate.NewServerRotateRank"):create()
    PopupViewController:addPopupInView(view)
end
function NewServerRotateView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

--更新免费倒计时
function NewServerRotateView:updateFreeTime(dt)
    local leftTime = self.ctrl.nextFreeTime - getTimeStamp()
    if leftTime > 0 then
        self.ui.m_lbLeftTime:setString(format_time(leftTime))
    else
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
        self.ctrl.leftFreeNum = self.ctrl.leftFreeNum + 1
        self:refreshUI()
    end
end
---活动倒计时
function NewServerRotateView:updateTime(dt)
	if not self.ctrl.endTime then return end
	 local leftTime = self.ctrl.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("41576279", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
	
end


function NewServerRotateView:onExit()
    unregisterScriptObserver(self, "NewServerRotate_refresh")
    unregisterScriptObserver(self, "NewServerRotate_data")
    ShopMallController.getAfterBuyTicketEvent():remove(self.refreshTicketNum,self)
    self:getScheduler():unscheduleScriptEntry(self.entry1)
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
end

function NewServerRotateView:onEnter()
  --  self:setTitleName(getLang("50030101"))  
    registerScriptObserver(self, self.refreshUI, "NewServerRotate_refresh")
    registerScriptObserver(self, self.refreshWheel, "NewServerRotate_data")
    ShopMallController.getAfterBuyTicketEvent():add(self.refreshTicketNum,self)
	self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
       self:updateTime(dt)
           end, 1, false))
     self:updateTime(0)
end





return NewServerRotateView
