
--钻石翻牌活动 翻牌鉴宝界面

local DiamondFlopView = class("DiamondFlopView", function()
        return CCNode:create()
    end)

function DiamondFlopView:ctor()
    self.ctrl = require("game.activity.DiamondFlop.DiamondFlopCtr"):getInstance()
    self.flopCard = {}
   
end

function DiamondFlopView:create()
    local view = DiamondFlopView.new()
    
  
    Drequire("game.activity.DiamondFlop.DiamondFlopView_ui"):create(view, 0)
    if view:initView() then return view end
end
function DiamondFlopView:initView()
    
    self:registerTouch()
    return true
end


function DiamondFlopView:refreshUI()
    self.ui.m_touchLayer:setTouchEnabled(true)
    self:refreshRateReward()
  
    self.ui.m_btnChange:setEnabled(true)

    local isCanOneClickFlop = self.ctrl:isCanOneClickFlop()
    self.ui.m_btnReset:setVisible(not isCanOneClickFlop)
    self.ui.m_btnReset:setEnabled(self.ctrl.leftIdentifyTimes > 0)
  
    self.ui.m_btnOneClick:setVisible(isCanOneClickFlop)
    self.ui.m_btnOneClick:setEnabled(true)

    self:createFlip()
end


function DiamondFlopView:createFlip()
    local len = #self.ctrl.flopInfo
    for i=1,12 do
       local data = self.ctrl.flopInfo[i]
       if  self.flopCard[i] then
           self.flopCard[i]:setVisible(data ~= nil)
       end
      
       if data  then
           if not self.flopCard[i]  then
                self.flopCard[i] = Drequire("game.activity.DiamondFlop.DiamondFlopCard"):create(data)
                local size =  self.flopCard[i]:getContentSize()
                local parentHeight = self.ui.m_touchLayer:getContentSize().height
                local x = (i-1)%4 * size.width
                local y = parentHeight - math.ceil(i/4)* size.height
                self.flopCard[i]:setPosition(ccp(x,y))
                self.ui.m_touchLayer:addChild(self.flopCard[i])
           
            end
           self.flopCard[i]:refreshCell(data)
        end
       
    end

    
end

function DiamondFlopView:refreshRateReward()
    local rewardIds = self.ctrl.allRewards[self.ctrl.chooseTreasureId].rewardIds
    local list = {}
    for i,v in ipairs(rewardIds) do
        local reward = GlobalData:call("getCachedRewardData", tostring(v))
        if reward == nil then
            table.insert(list,v)
        end
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    else
        local data = {}
        for i,id in ipairs(rewardIds) do
            local reward = GlobalData:call("getCachedRewardData", tostring(id))
            local rewardData = arrayToLuaTable(reward)
            for j,v in ipairs(rewardData) do
                local key = v.value.id.."x" ..v.value.num 
                if i == 1 then
                     --处理创建稀有奖池
                   
                    if not self.ctrl.rateRewardPool[key] then
                        self.ctrl.rateRewardPool[key] = 1
                    end
                    v.showParticle = 1
                   
                end
                v.value.num =   v.value.num * 2
                v.isGet = self.ctrl.flopRewards[key] or false
                table.insert(data,v)

            end
        end
        self.ui:setTableViewDataSource("m_listTableView", data)
       
    end

  end

function DiamondFlopView:registerTouch( ... )
    -- body
       local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)
     self.ui.m_touchLayer:setSwallowsTouches(true)
  
  end


function DiamondFlopView:onTouchBegan( x,y )
    if self.ui.m_touchLayer:isVisible(true) and  touchInside( self.ui.m_touchLayer, x, y) then
        self.startTouchPt = cc.p(x, y)
        return true
    end
    return false

end

function DiamondFlopView:onTouchEnded(x,y)
    if not  touchInside( self.ui.m_touchLayer, x, y) then
      return
    end
    local dis = 10
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end
  
    for i,v in ipairs(self.flopCard) do
        if v:isVisible() and touchInside(v, x, y) and v:isCanTouch() then

            local myDiamond = PlayerInfoController:getCrystalGold()
            if self.ctrl.leftfreeFlop == 0 and  myDiamond < self.ctrl.nextDiamond and  v.info.status == 0 then
                -- 剩余免费次数 == 0 没翻开过的牌消耗钻石
                local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
                PopupViewController:call("addPopupView", view)
                return
            end
            self.ui.m_touchLayer:setTouchEnabled(false)
            v:setSelect(true)
            local lastFlopId = tonumber(self.ctrl.lastFlopCard)
            local param = {id = i}
            self.ctrl:reqFlop(param,function()
                --翻拍成功回调
                self:clipAction(v,lastFlopId,i)
            end,function (  )
                --翻牌失败回调
                v:setSelect(false)
                self.ui.m_touchLayer:setTouchEnabled(true)
            end)
        end
    end
end


function DiamondFlopView:clipAction(card,lastFlopId,index)
        card:setSelect(false)
        local lastCard = self.flopCard[lastFlopId]
        local data = self.ctrl.flopInfo[index]
        if not lastCard or  data.status == 3 then
            card:runFlipAction(function (  )
                self:refreshUI()
                 if data.status == 3  then
                    --翻牌成功处理
                    local rewards = {{itemId = data.item.itemId,num = data.item.num*2}}
                    self:flyReward(rewards)
                 end
                
            end)
        else
            card:runFlipAction(function (  )
                card.info.status = 1
                card:refreshCell(card.info)
            end)
            local delayTime = cc.DelayTime:create(0.8)
            local callFunc = cc.CallFunc:create(function (  )
                lastCard:runFlipAction()
                card:runFlipAction(function (  )
                    self:refreshUI()
                end)
            end)
            self:runAction(cc.Sequence:create(delayTime,callFunc))
        end
end
function DiamondFlopView:flyReward( items )
      local flyTab = {}
       for i,v in ipairs(items) do
         local add = v.num
         local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(v.itemId))
         local reward = 
            {
                type = "7"
                ,value = {
                    count = tinfo and tostring(tinfo:call("getCNT")) or tostring(add),
                    itemId = v.itemId,
                    rewardAdd = tostring(add),
                    uuid = tinfo and tinfo:call("getUuid") or ""
                }
            }
         table.insert(flyTab,reward)
       end
       createTableFlyReward(flyTab, false)
    
end
function DiamondFlopView:onClickBtnChange()
    local text = getLang("52132128")
    local function callBack(  )
        self.ctrl:reqChange()
        self:setVisible(false)
    end

    YesNoDialog:show(text,callBack)
    
end
function DiamondFlopView:onClickBtnReset()
   
    local text =  getLang("52132127")
    local function callBack(  )
           self.ui.m_btnReset:setEnabled(false)
           self.ctrl:reqReset()
        end
    YesNoDialog:show(text,callBack)
end
--点击一键翻牌
function DiamondFlopView:onClickBtnOneClick()
    local text =  getLang("52132135") 
    local function callBack(  )
          self.ui.m_btnOneClick:setEnabled(false)
          self:reqOneClickFlop()
        end
    YesNoDialog:show(text,callBack)
end
function DiamondFlopView:reqOneClickFlop(  )
    local isCanOneClickFlop , oneClickFlopCards = self.ctrl:isCanOneClickFlop()
    local function refreshFunc( tbl )
        --一键翻牌动作 执行后刷新
        self:refreshUI()
        if tbl.itemInfo then
            local rewars = {}
            local temp = string.split(tbl.itemInfo,"|")
            for i,v in ipairs(temp) do
                local itemStr = string.split(v,";")
                table.insert(rewars,{itemId = itemStr[1],num = tonumber(itemStr[2])})
            end
            self:flyReward(rewars)
        end
    end
    local successFunc = function (  tbl)
        -- 一键翻牌请求成功后飞奖励
        for i,v in ipairs(oneClickFlopCards) do
            local card = self.flopCard[v]
            if card then
                
                local callBack =  i == #oneClickFlopCards and refreshFunc(tbl) 
                card:runFlipAction(callBack)
            end
        end
    end
    self.ctrl:reqFlop({isAll = true},successFunc)
end

function DiamondFlopView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DiamondFlopView:onExit()
   unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function DiamondFlopView:onEnter()
   -- self:setTitleName(getLang("50030101"))
   registerScriptObserver(self, self.refreshRateReward, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end





return DiamondFlopView
