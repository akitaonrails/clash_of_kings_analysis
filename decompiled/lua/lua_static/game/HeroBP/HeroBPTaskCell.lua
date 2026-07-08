--英雄BP任务cell
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local HeroBPTaskCell = class("HeroBPTaskCell", function () return CCTableViewCell:new() end)
function HeroBPTaskCell:create(ccbi)
    local cell = HeroBPTaskCell.new()
    ccbi = ccbi..".ccbi"
    utils.getExtendClass( "Template_ui" ):create(cell,ccbi,0,nil,true, {"onClickBtnGet","onClickBtnBuy"})
    if cell:initCell() then
       return cell	
    end
end

function HeroBPTaskCell:initBullionDtata()
    local size =    self:getContentSize()    
    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})
   
end 

function HeroBPTaskCell:ctor()
    self.ctrl = require("game.HeroBP.HeroBPController").getInstance()
end
function HeroBPTaskCell:initCell()
    TableViewSmoker:createView(self.ui, "m_tbReward", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
    TableViewSmoker:createView(self.ui, "m_tbGift", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
    self:initBullionDtata()
    return true
end

function HeroBPTaskCell:refreshCell(info, idx)
    self.info = info
    self.index = idx + 1
    -- 描述 type=163||164的读para1
    local specialTarget =  self.ctrl:getSpecialTargetNum(info.id)
    local descTarget = string.isNilOrEmpty(specialTarget) and info.target or specialTarget
    self.ui.m_labelDes:setString(getLang(info.dialogId, descTarget))
    local tempLb = cc.Label:createWithSystemFont(getLang(info.dialogId, descTarget), "Helvetica", 20)
    local width = tempLb:getContentSize().width
    width = width > 500 and 500 or width
    -- 进度
    self.ui.m_labelProcess:setString(table.concat({"(",info.now,"/",info.target,")"}) ) --{0}/{1}
    local color = info.now < info.target and cc.c3b(255,0,0) or cc.c3b(0,255,0)
    self.ui.m_labelProcess:setColor(color)
    -- local aw = 640 -  self.ui.m_labelDes:getContentSize().width - self.ui.m_labelDes:getContentSize().width
    -- self.ui.m_labelDes:setPositionX(aw/2)
    self.ui.m_labelProcess:setPositionX(self.ui.m_labelDes:getPositionX() 
        + width
        + self.ui.m_labelProcess:getContentSize().width + 4)
    
    -- 按钮
    self.ui.m_btnGet:setEnabled(info.status  == self.ctrl.taskState.FINISH_NOT_REWARD )
    -- 164234=领取  164236=已领取
    local rewardBtnTile = info.status  == self.ctrl.taskState.FINISH_AND_REWARD  and getLang("164236") or getLang("164234")
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, rewardBtnTile)
    
    local btnEnabled = info.status > self.ctrl.taskState.NOT_FINISH and (info.buyTimes < info.buyLimit or info.buyLimit == 0 )
    self.ui.m_btnBuy:setEnabled(btnEnabled)
    if (info.buyLimit > 0 and info.buyTimes >= info.buyLimit) then
     --   CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, getLang("169108"))
         if  self.payButton then 
            self.payButton:setString(getLang('169108'),false)
          end 
          self.ui.m_pLabelPrice:setString(getLang("169108"))
    else
        local goldExchangeList = LiBaoController.getInstance():getGoldExchangeList()
        local exchangeItem = goldExchangeList[info.giftId] or {}
        local price =getLang("162013").. LuaController:call("getDollarString", "", exchangeItem.product_id or "")
        --CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBuy, price)
       
        if  self.payButton then 
            local  bullionPrice = math.ceil(tonumber(exchangeItem.dollar or 0))
            self.payButton:setString(bullionPrice)
        end 

         self.ui.m_pLabelPrice:setString(price)

    end

    if info.buyLimit > 0 then
        self.ui.m_timeLimit:setVisible(true)
        local limitTxt = getLang("9461106", table.concat({tostring(info.buyTimes), "/", tostring(info.buyLimit)}))
        self.ui.m_timeLimit:setString(limitTxt)
    else
        self.ui.m_timeLimit:setVisible(false)
    end
    local rewards = GlobalData:call("getCachedRewardData", tostring(info.rewardId))
    TableViewSmoker:refreshTableView(self.ui, "m_tbReward",  arrayToLuaTable(rewards))
    local rewardsGift = GlobalData:call("getCachedRewardData", tostring(info.giftRewardId))
    TableViewSmoker:refreshTableView(self.ui, "m_tbGift", arrayToLuaTable(rewardsGift))
end

function HeroBPTaskCell:onEnter(  )
   
end
function HeroBPTaskCell:onExit(  )
  
end
-- 点击领取
function HeroBPTaskCell:onClickBtnGet()
    self.ui.m_btnGet:setEnabled(false)
    self.ctrl:reqReward( self.info.id,self.info.type ,self.index,self.info.actId )
end
-- 点击购买
function HeroBPTaskCell:onClickBtnBuy()	
    self.ui.m_btnBuy:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.info.giftId )
end

return HeroBPTaskCell