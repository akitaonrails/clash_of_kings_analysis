local GodGiftMainView = class("GodGiftMainView", cc.Layer)

function GodGiftMainView:create(viewSize)
    local view = GodGiftMainView.new()
    Drequire("game.WelfareIntegrate.godGift.GodGiftMainView_ui"):create(view, 1, viewSize)
    if view:initView() then return view end
end

function GodGiftMainView:ctor()
    self.ctrl = require("game.WelfareIntegrate.godGift.GodGiftController").getInstance()
end

function GodGiftMainView:initView()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_luckyGuyBtn, getLang("681004"))
    self.ctrl:reqData()
   
    return true
end

function GodGiftMainView:updateView()
    local viewSize = self.ui.m_listNode:getContentSize()
    self.ui.m_nodeDouble:setVisible(false)
    self.ui.m_sprItemDouble:setVisible(false)
   --刷新累计宝箱
    self:refreshBox()
    
    if self.ctrl:isChooseState() then
        local chooseNode = Drequire("game.WelfareIntegrate.godGift.GodGiftChooseNode"):create(viewSize)
        self.ui.m_listNode:addChild(chooseNode)
        self.ui.m_itemDescNode:setVisible(false)
    else
        if not self.otherNode then
            self.otherNode = Drequire("game.WelfareIntegrate.godGift.GodGiftOtherNode"):create(viewSize)
            self.ui.m_listNode:removeAllChildren()
            self.ui.m_listNode:addChild(self.otherNode)
               
        end
        self.ui.m_itemDescNode:setVisible(true)
        self.ui.m_nodeDouble:setVisible(not self.ctrl:isRewardGetState()) 
       
        self.ui.m_sprItemDouble:setVisible(self.ctrl.canTwice == false)  
        self.ui.m_sprLock:setVisible(self.ctrl.canTwice == true)  

        
            self.ui.m_nodeEffect:removeAllChildren()
             self.ui.m_nodeEffect1:removeAllChildren()
             local node = self.ctrl.canTwice  and self.ui.m_nodeEffect1 or self.ui.m_nodeEffect
            local params = {}
            --params.tblParticles = self:getItemParticle(itemData.itemId,itemData.type)
            params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
            params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
            params.isCreateNewParNode = true
            params.scale =1

            node:addChild(createParticlesNode(params))
        
    end
end

function GodGiftMainView:updateItem()
    local desc = getLang("681010")
    if self.ctrl:isRewardGetState() then 
        desc = getLang("681011")
    end

    if self.lastNum then
        local add = self.ctrl.itemNum - self.lastNum
        if add > 0 then
            self:playAddAni(add)
        end
    end

    self.ui.m_itemGetTitle:setString(desc .. CC_CMDITOA(self.ctrl.itemNum))
    self.lastNum = self.ctrl.itemNum

    local size = self.ui.m_itemGetTitle:getContentSize()
    local inviteExtern = self.ctrl:getInviteExtern(self.ctrl.help)
    if inviteExtern > 0 then
        self.ui.m_itemGet2:setVisible(true)
        self.ui.m_itemGet2:setString("+" .. CC_CMDITOA(inviteExtern))

        local externSize = self.ui.m_itemGet2:getContentSize()
        self.ui.m_itemGetTitle:setPositionX(-externSize.width / 2)
        self.ui.m_itemGet2:setPositionX(size.width / 2 + 5 - externSize.width / 2)
        size.width = size.width + externSize.width
    else
        self.ui.m_itemGet2:setVisible(false)
    end

    self.ui.m_fontBg:setContentSize(cc.size(size.width + 58, 60))
    self.ui.m_itemNode:removeAllChildren()
    
    local itemId = self.ctrl.itemId
    LibaoCommonFunc.createDataItemTouchNode(
        {
            itemData = {
                            type = 0,
                            itemId = atoi(itemId),
                        },
            iconNode = self.ui.m_itemNode,
            iconSize = 94,
            beTouch = true,
        }
    )
    
    local iconBg = self.ui.m_itemNode:getChildByTag(GOODS_BG_TAG)
    if iconBg then
        local data = self.ctrl:getConfigData(itemId)
        local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", atoi(data.color))
        local spriteframe = CCLoadSprite:call("loadResource", bgPath)
        iconBg:setDisplayFrame(spriteframe)
    end
end

function GodGiftMainView:playAddAni(add)
    self.ui.m_aniNode:removeAllChildren()

    local strShow = getLang("681642", CC_CMDITOA(add))
    -- local strShow = "+" .. CC_CMDITOA(add)
    local label = cc.Label:createWithSystemFont(strShow, "Helvetica", 24, cc.size(0.0,0))
    label:setColor(cc.c3b(132, 233, 170))
    self.ui.m_aniNode:addChild(label)

    local moveBy = cc.MoveBy:create(2, ccp(0, 58))
    local fadeOut = cc.FadeOut:create(2)
    local spawn = cc.Spawn:create(moveBy, fadeOut)
    label:runAction(spawn)
end

function GodGiftMainView:update(dt)
    local now = GlobalData:call("getTimeStamp")
    local remain = self.ctrl.finishTime - now 

    if self.ctrl:isRewardGetState() then
        self.ui.m_finishTime:setString(getLang("681643", format_time(remain)))
    else
        remain = remain > 0 and format_time(remain) or getLang("681009")
        self.ui.m_finishTime:setString(getLang("681008") .. " " .. remain)
    end
end

function GodGiftMainView:onEnter()
    local function updatefunc (dt) self:update(dt) end
    self.m_entryId = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false))
    registerScriptObserver(self, self.updateView, "GodGift.StateChange")
    registerScriptObserver(self, self.updateItem, "GodGift.AniFinish")
    registerScriptObserver(self, self.buyDoubleSucess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end

function GodGiftMainView:onExit()
    unregisterScriptObserver(self, "GodGift.StateChange")
    unregisterScriptObserver(self, "GodGift.AniFinish")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
     unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
     unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
function GodGiftMainView:buyDoubleSucess(ref)
    -- body
     local id = ref and ref:getCString()
     if id and id == "764491" then
          self.ctrl:reqData()       
     end
   
    

end

function GodGiftMainView:onClickRule()
    local view = Drequire("game.WelfareIntegrate.godGift.GodGiftHelpRuleView"):create()
	PopupViewController:addPopupView(view)
end

function GodGiftMainView:onClickTip()
    -- local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("681003"))
    -- PopupViewController:addPopupView(view)
    FaqHelper:call("showSingleFAQ", "45311")
end
function GodGiftMainView:onClickLuckyGuy()
    local view = Drequire("game.WelfareIntegrate.godGift.GodGiftLuckyGuyView"):create()
	PopupViewController:addPopupView(view)
end
function GodGiftMainView:onClickBtnDouble( ... )
    -- body
      if self.ctrl.canTwice == false then
        YesNoDialog:call("show", getLang("681412") )
         return
      end
   
       self.ui.m_btnDouble:setEnabled(false)
       self.ctrl:reqCheckPayCmd("godGift.checkTwice",function ( tbl )
          -- body
           
            self.ui.m_btnDouble:setEnabled(true)

            if type(tbl) == "boolean"  then
              return
            end
            local function confirmFunc()
                  LiBaoController.getInstance():callPayment("764491")  
                  PopupViewController:call("removePopupView", self.dialog)
                  self.dialog = nil
             end
            
            self.dialog = YesNoDialog:call("show", getLang("681402"),cc.CallFunc:create(confirmFunc) )         
            self.dialog:call("setYesButtonTitle", self.ctrl.doublePrice)             
            

      end)
   
end
function GodGiftMainView:onClickBtnBox()
    -- body
   self:getRewardBack()
   
end
function GodGiftMainView:getRewardBack(ref)
    
   if ref and ref:getCString() ~= self.ctrl.boxRewardId then
      return
   end
  
   local reward = GlobalData:call("getCachedRewardData", self.ctrl.boxRewardId)
   if reward then
      local rewardData = arrayToLuaTable(reward)
      if #rewardData > 0 then
        local p = {
            data=rewardData,
            title=getLang("682681"),
            canReceive = self.ctrl.signTimes - self.ctrl.delTimes >= 0,
            callback = function()
                self.ctrl:reqGetBoxReward()
            end,
            newCCB = true,
            tipsText = getLang("682682")
        }
        local view = Drequire("game.CommonPopup.RewardShowView").createEx(p)
        PopupViewController:addPopupView(view)
      end
   else
      GlobalData:call("requestRewardData", self.ctrl.boxRewardId)
   end
end

function GodGiftMainView:refreshBox()
    self.ui.m_nodeBox:setVisible(false)
    if self.ctrl.signTimes and self.ctrl.delTimes then
        self.ui.m_nodeBox:setVisible(true)
        self.ui.m_lbBox:setString(self.ctrl.signTimes.. "/"..self.ctrl.delTimes)
        local color = self.ctrl.signTimes < self.ctrl.delTimes and cc.c3b(255, 0, 0) or cc.c3b(255, 255, 255)
        self.ui.m_lbBox:setColor(color)
        if self.ctrl.signTimes < self.ctrl.delTimes then
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spBox, true)
            self.ui.m_spBoxRed:setVisible(false)
        else
            -- body
            self.ui.m_spBoxRed:setVisible(true)
            CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_spBox, false)
        end
    end
end

return GodGiftMainView