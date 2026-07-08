--厉兵秣马金币捐献 界面
local TroopsTranningDonateGold = class("TroopsTranningDonateGold", PopupBaseView)

function TroopsTranningDonateGold:create()
    local view = TroopsTranningDonateGold.new()
  
    Drequire("game.troopsTranningRank.TroopsTranningDonateGold_ui"):create(view, 0)
    if view:initView() then return view end
end

function TroopsTranningDonateGold:ctor()
    self.ctrl = require("game.troopsTranningRank.TroopsTranningRankController").getInstance()
end

function TroopsTranningDonateGold:initView()


    local gold = GlobalDataCtr.getPlayerGold()
   
     --创建滑动条
     local gold = GlobalDataCtr.getPlayerGold()
     self.selectNode = Drequire("game.FestivalActivities.SixAnniversary.FestivalActBatchSelectNode"):create({editBg = "ICON_gouxuankuang02.png",maxNum = gold ,minNum = 0, changeVCallback = function (num)
        self.donateGold = num
        self.ui.m_btnDonate:setEnabled( self.selectNode:getCurNum() > 0) 
        self.ui.m_lbScore:setString(getLang("10200463",num * (self.ctrl.goldScoreConfig or 1)))
     end
   },"TroopsTranningBatchSelect.ccbi")
    if self.selectNode then
       self.ui.m_nodeSelect:addChild(self.selectNode)
    end
    self:refreshUI()
   
    return true
end
function TroopsTranningDonateGold:refreshUI()
    local gold = GlobalDataCtr.getPlayerGold()
    if self.selectNode then
       
         self.selectNode:refreshData({maxNum = gold})
         self.ui.m_btnDonate:setEnabled(gold > 0 and self.selectNode:getCurNum() > 0) 
         self.ui.m_lbScore:setString(getLang("10200463",0))
    end
   
    self.ui.m_lbGold:setString(getLang("52145743")..gold)
    self.ui.m_sprGold:setPositionX(self.ui.m_lbGold:getPositionX() - self.ui.m_lbGold:getContentSize().width-25)

    self.ui.m_lbScore:setString(getLang("10200463",self.selectNode:getCurNum()  * (self.ctrl.goldScoreConfig or 1)))
   
end


function TroopsTranningDonateGold:onClickDonate()
    local localTip = "TroopsTranningDonateGold"..PlayerInfoController:getUid()
    local lastTime = CCUserDefault:sharedUserDefault():getIntegerForKey(localTip, 0)
    local isToday = ActivityController:call("checkIsToday", lastTime)
    if not isToday then
        --弹提示
        local data = { title = "52145766",
        btnCallBack = function ()
          self.ui.m_btnDonate:setEnabled(false)
          self.ctrl:reqDonateGold(self.donateGold)
        end,
        localTip = localTip
    }
    local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"TroopsTranningConfirm.ccbi")
    PopupViewController:call("addPopupView", view)
    else
       --直接捐献
       self.ui.m_btnDonate:setEnabled(false)
       self.ctrl:reqDonateGold(self.donateGold)

    end
    

 end
function TroopsTranningDonateGold:onClickCancel()
    self.ui.m_btnDonate:setEnabled(false)
    self.ui.m_lbScore:setString(getLang("10200463",0))
    if self.selectNode then
       self.selectNode:refreshData({curNum = 0})
    end

end

function TroopsTranningDonateGold:onEnter(  )
   
    registerScriptObserver(self, self.refreshUI, "TroopsTranning_refresh")
end
function TroopsTranningDonateGold:onExit(  )
    unregisterScriptObserver(self, "TroopsTranning_refresh")
end
function  TroopsTranningDonateGold:onCloseButtonClick()

     PopupViewController:call("removePopupView", self)
end
function TroopsTranningDonateGold:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52145745"))
    PopupViewController:addPopupView(view)
end
return TroopsTranningDonateGold
