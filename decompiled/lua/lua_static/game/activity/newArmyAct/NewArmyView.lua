
--新兵补给活动view
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local NewArmyView = class("NewArmyView", function()
        return PopupBaseView:create()
    end)

function NewArmyView:ctor()

    

     self.ctrl = require("game.activity.newArmyAct.NewArmyCtr"):getInstance()
     self.curTag = 1
    
end

function NewArmyView:create(data)
    local view = NewArmyView.new()
    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
     CCLoadSprite:call("loadDynamicResourceByName", "newArmy_face")
     local path = "game.activity.newArmyAct.NewArmyView_ui"
     GlobalDataCtr.LoadLayerByCokPayment(path,view,0,winSize,66,"m_RootNode")
   
  --  Drequire("game.activity.newArmyAct.NewArmyView_ui"):create(view, 0)
    if view:initView(data) then return view end
end
function NewArmyView:initView(data)
    self.ui.m_titleTxt:setString(getLang("50030101"))
    self.ctrl:reqData()
    return true
end

function NewArmyView:cellSizeForTable(tab, idx)
    if idx == (#self.ctrl.giftData - 1 or 0 )then
        return 640, 300
    else
        return 640, 165
    end
end
function NewArmyView:refreshUI()
    --刷新宝箱
    self.ui.m_freeBoxRecieved:setVisible(self.ctrl.isFreeBoxGet == true)
    self.ui.m_freeBoxClosed:setVisible(self.ctrl.isFreeBoxGet == false)
    self.ui.m_FreeBoxBtn:setEnabled(self.ctrl.isFreeBoxGet == false and self.ctrl.nextfreeBoxTime <= getTimeStamp())
    local text = self.ctrl.isFreeBoxGet == true and "50030103" or "50030102"
    self.ui.m_lbFree:setString(getLang(text))
    --本服统计购买人数
    local scoreData = self.ctrl.scoreData 
    if scoreData then
        local parent = self.ui.m_nodePro
         local progressBarSize = parent:getContentSize()
         local viewWidth = progressBarSize.width
        
          local progressView =
             createACommonProgressView(
             scoreData.award,
             scoreData.pro,
             function(one)
                self.ctrl:reqReward(scoreData.type,one.id)
             end,
             viewWidth
         )
         if  progressView then
             parent:removeAllChildren()
             progressView:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
             parent:addChild(progressView)
         end
     end
    
    self:refreshBtn()
    
end
function NewArmyView:refreshBtn()
    
    for i = 1, 2 do
        self.ui["m_btn"..i]:setEnabled(i ~= self.curTag)
    end
  
    --新兵专属礼包
    self.ui.m_nodeLibao:setVisible(self.curTag == 2)
    self.ui.m_nodeTV:setVisible(self.curTag == 1)
   
    if self.curTag == 1 then
        -- 等级限购礼包
     
        self.ui:setTableViewDataSource("m_nodeTV",self.ctrl.giftData)
    elseif self.curTag == 2 then
        --新兵专属礼包
        if not self.specialBagNode then
            local size = self.ui.m_nodeLibao:getContentSize()
            self.clipNode = CCClipNode:call("create", size.width, size.height)
            self.clipNode  = tolua.cast(self.clipNode , "cc.Node")
            self.ui.m_nodeLibao:addChild(self.clipNode)
            self.specialBagNode =  Drequire("game.activity.newArmyAct.NewArmyLibaoNode"):create({self.ctrl.show_type}, size)
            if self.specialBagNode then
                self.clipNode:addChild(self.specialBagNode)
            end
           
        end

    end
end
---活动倒计时
function NewArmyView:updateTime(dt)
	if not self.ctrl.endTime then return end
	 local leftTime = self.ctrl.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("41576279", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
	
end


function NewArmyView:payFinished()
   self.ctrl:reqData()
end
function NewArmyView:onClickBtn(pSender, event)
     local tag = pSender:getTag()
     if tag < 1 or tag > 2 then return end
  
     if tag ~= self.curTag then
        self.curTag = tag
        self:refreshBtn()
     end
end
function NewArmyView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("50030123"))
	PopupViewController:addPopupView(view)
end
function NewArmyView:onFreeBoxBtn()
    self.ui.m_FreeBoxBtn:setEnabled(false)
    self.ctrl:reqReward(0)
end

function NewArmyView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function NewArmyView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "NewArmyView_refresh")
    self:getScheduler():unscheduleScriptEntry(self.entry)
end

function NewArmyView:onEnter()
    self:setTitleName(getLang("50030101"))
     registerScriptObserver(self, self.payFinished, PAYMENT_COMMAND_RETURN)
     registerScriptObserver(self, self.refreshUI, "NewArmyView_refresh")
     self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
       self:updateTime(dt)
           end, 1, false))
     self:updateTime(0)
end





return NewArmyView
