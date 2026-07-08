local RechargeLegendKingdomCell =
    class(
    "RechargeLegendKingdomCell",
    function()
        return cc.Layer:create()
    end
)

RechargeLegendKingdomCell.m_bgHeight = 130
local icon_size = 80

function RechargeLegendKingdomCell:create(idx)
    local ret = RechargeLegendKingdomCell.new()
    Drequire("game.RechargeLegendKingdom.RechargeLegendKingdomCell_ui"):create(ret)
    function onTouch(eventType, x, y)
        if eventType == "began" then
            return ret:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return ret:onTouchMoved(x, y)
        else
            return ret:onTouchEnded(x, y)
        end
    end
    ret:setTouchEnabled(true)
    ret:registerScriptTouchHandler(onTouch)
    return ret
end

local RewardTblViewSuper = Drequire("game.CommonPopup.RewardTblView")
local RewardTblViewImpl = class("RewardTblViewImpl",RewardTblViewSuper)

function RewardTblViewImpl:create(rewardId,maxShowNum,forceShowLen)
    local view = RewardTblViewImpl.new()
    view.cellSizeForTable = self.cellSizeForTable
    view.initView = self.initView

    Drequire("game.CommonPopup.RewardTblView_ui"):create(view,0)
    if view:initView(rewardId,maxShowNum,forceShowLen) then
        return view
    end
end

function RewardTblViewImpl:initView(rewardId,maxShowNum,forceShowLen)
    if rewardId == nil then
        return false
    end
    self.rewardId = rewardId
    self.maxShowNum = maxShowNum
    if forceShowLen then
        self.forceShowLen = forceShowLen
    end

    self.ui.m_listTableView:setDelegate()
    self:setRewardData()
    return true
end

function RewardTblViewImpl:cellSizeForTable(  )
    return 70,90
end

function RechargeLegendKingdomCell:convertItemStrToRwdTbl(itemStr, neededIds)
    return require('game.RechargeLegendKingdom.RechargeLegendKingdomMgr').getInstance():convertItemStrToRwdTbl(itemStr, neededIds)
end

function RechargeLegendKingdomCell:getLibaoShowItem( libaoId )
    return require('game.RechargeLegendKingdom.RechargeLegendKingdomMgr').getInstance():getLibaoShowItem(libaoId)
end

function RechargeLegendKingdomCell:refreshCell(info, idx)
    dump(info, "RechargeLegendKingdomCell:refreshCell+++", 10)

    self.m_click_state__ = nil
    if not info.type then
        return
    end
    self.ui.m_picNode:removeAllChildren()
    self.m_type = info.type
    self.m_level = info.level
    self.m_info = info
    if info.personal then self.m_personal = info.personal end
    if info.userCharge then self.m_userCharge = info.userCharge end

    self.ui.m_pTableViewRwd:removeAllChildren()

    self.ui.m_picTouch:setVisible(true)
    if self.ui.btn_Charge.m_redDot then
        self.ui.btn_Charge.m_redDot:setVisible( false )
    end
    if info.type == 1 or info.type == 2 then
        self.ui.node_reward:setVisible(true)
        self.ui.node_des:setVisible(false)
        local str = "9200741"
        if info.type == 2 then
            str = "9200756"
        end
        self.ui.m_sentLabel:setString(getLang("9200713"))
        self.ui.m_titleTxt:removeAllChildren()
        local current = info.current
        if tonumber(info.current) < tonumber(info.kingdom) then
            current = "<s 22><c ff0000ff>" .. current .. "<s 22><c ffde00ff>"
        end
        local lb = IFHyperlinkText:call("create","<s 22><c ffde00ff>" .. getLang(str, current, info.kingdom),self.ui.m_titleTxt:getContentSize(), false, false)
        lb:setAnchorPoint(cc.p(0,0))
        self.ui.m_titleTxt:addChild(lb)
        local pic = CCLoadSprite:call("createSprite", info.pic .. ".png")
        self.ui.m_picNode:addChild(pic)
        self.ui.btn_Charge:setEnabled(tonumber(info.current) >= tonumber(info.kingdom))
        CCCommonUtilsForLua:setButtonTitle(self.ui.btn_Charge, getLang("101313"))

        if not string.isNilOrEmpty(info.finishCount) then
            local notReward = info.finishCount == '0'
            self.ui.btn_Charge:setVisible(notReward)
        else
            if self.m_type == 1 then
                self.ui.btn_Charge:setVisible(tonumber(info.kingdom) > tonumber(info.rewardCharge))
            elseif self.m_type == 2 then
                self.ui.btn_Charge:setVisible(tonumber(info.kingdom) > tonumber(info.rewardNum))
            elseif self.m_type == 5 then
                self.ui.btn_Charge:setVisible(true)
            end
        end
        self.ui.txt_btn:setVisible(true)
        self.ui.txt_btn:setString(getLang("9200742"))
        if self.ui.txt_btn.m_oriPosX then
            self.ui.txt_btn:setPositionX(self.ui.txt_btn.m_oriPosX)
        end
        

        local listReward = RewardTblViewImpl:create(info.reward, 6)
        self.ui.m_pTableViewRwd:addChild(listReward)
        listReward:setCellBGVisible(false)
    elseif info.type == 3 then
        self.ui.node_reward:setVisible(false)
        self.ui.node_des:setVisible(true)
    elseif info.type == 4 then --礼包购买
        self.ui.node_reward:setVisible(true)
        self.ui.node_des:setVisible(false)

        local pLibao = LiBaoController.getInstance():getGoldExchangeItemById(info.exchangeId)
        local tr = self:convertItemStrToRwdTbl(pLibao.item)
        local listReward = RewardTblViewImpl:create(tr, 4)
        self.ui.m_pTableViewRwd:addChild(listReward,0)
        listReward:setCellBGVisible(false)

        local max_buy_num = tonumber(info.buyLimit or '1')
        local now_buy_num = tonumber(info.nowBuyTime or '0')
        local can_buy = now_buy_num < max_buy_num
        self.ui.txt_btn:setString(getLang("9800074",max_buy_num - now_buy_num,max_buy_num))

        if not self.ui.txt_btn.m_oriPosX then
            self.ui.txt_btn.m_oriPosX = self.ui.txt_btn:getPositionX()
        end

        self.ui.txt_btn:setPositionX(620)

        self.ui.btn_Charge:setEnabled(can_buy and info.isCondOk and (not not pLibao))
        self.ui.btn_Charge:setVisible(true)
        local label = pLibao and LuaController:call("getDollarString", pLibao.dollar, pLibao.product_id) or getLang("103073")
        CCCommonUtilsForLua:setButtonTitle(self.ui.btn_Charge, label)

        local str = info.exchangeType == '2' and "9200756" or "9200741"
        self.ui.m_titleTxt:removeAllChildren()
        local current = info.nowValue
        if tonumber(info.nowValue) < tonumber(info.target) then
            current = "<s 22><c ff0000ff>" .. current .. "<s 22><c ffde00ff>"
        end
        local lb = IFHyperlinkText:call("create","<s 22><c ffde00ff>" .. getLang(str, current, info.target),self.ui.m_titleTxt:getContentSize(), false, false)
        lb:setAnchorPoint(cc.p(0,0))
        self.ui.m_titleTxt:addChild(lb)

        
    elseif info.type == 5 then --王国充值达数额后的免费奖励
        self.ui.node_reward:setVisible(true)
        self.ui.node_des:setVisible(false)
        local str = "9200741"
        self.ui.m_sentLabel:setString(getLang("9200713"))
        self.ui.m_titleTxt:removeAllChildren()
        local current = info.current
        if tonumber(info.current) < tonumber(info.kingdom) then
            current = "<s 22><c ff0000ff>" .. current .. "<s 22><c ffde00ff>"
        end
        local lb = IFHyperlinkText:call("create","<s 22><c ffde00ff>" .. getLang(str, current, info.kingdom),self.ui.m_titleTxt:getContentSize(), false, false)
        lb:setAnchorPoint(cc.p(0,0))
        self.ui.m_titleTxt:addChild(lb)
        -- local pic = CCLoadSprite:call("createSprite", info.pic .. ".png")
        -- self.ui.m_picNode:addChild(pic)
        local num_ok = tonumber(info.current) >= tonumber(info.kingdom)
        local status_ok = info.canFreeReward == '1'
        self.ui.btn_Charge:setEnabled(status_ok and num_ok)
        self.ui.btn_Charge.m_clickToFree = status_ok and num_ok
        CCCommonUtilsForLua:setButtonTitle(self.ui.btn_Charge, (num_ok and not status_ok) and getLang("101312") or getLang("101313"))
        self.ui.btn_Charge:setVisible(true)
        self.ui.txt_btn:setVisible(false)
        self.ui.m_picTouch:setVisible(false)
        local listReward = RewardTblViewImpl:create(info.reward, 6)
        self.ui.m_pTableViewRwd:addChild(listReward)
        listReward:setCellBGVisible(false)

        local redDot = self.ui.btn_Charge.m_redDot
        if not redDot then
            redDot = utils.getExtendClass( "redDot" ):create()
            self.ui.btn_Charge:addChild(redDot)
            self.ui.btn_Charge.m_redDot = redDot
            local ts = self.ui.btn_Charge:getContentSize(  )
            redDot:setPosition( cc.p(ts.width - 10,ts.height - 10) )
        end
        redDot:setVisible( status_ok and num_ok )
    end
end

function RechargeLegendKingdomCell:onEnter()
end

function RechargeLegendKingdomCell:onExit()
end

function RechargeLegendKingdomCell:onClickChargeBtn(pSender)
    if utils.delayClickBtn(self,1) then
        return
    end

    if pSender.m_clickToFree then
        require('game.RechargeLegendKingdom.RechargeLegendKingdomMgr').getInstance():requestFreeReward()
        return
    end

    if self.m_info.type == 4 then
        local eid = self.m_info.exchangeId
        LiBaoController.getInstance():callPayment(eid)
        return
    end

    local function fun()
        local path = "game.LiBao.LibaoCommonPopupView"
        local view = Drequire(path):create()
        PopupViewController:addPopupView(view)
    end
    local dialog = YesNoDialog:call("show", getLang("9200750", self.m_info.level_coin or ''), cc.CallFunc:create(fun)) -- 9200750=尊敬的领主：个人档位达到{0}才能领取
    dialog:call("setYesButtonTitle", getLang("180042")) --180042=去充值
end

function RechargeLegendKingdomCell:onTouchBegan(x, y)
    if not self.ui.m_picTouch:isVisible(  ) then
        return false
    end
    if touchInside(self.ui.m_picTouch, x, y) then
        return true
    end
    return false
end

function RechargeLegendKingdomCell:onTouchMoved(x, y)
    return false
end

function RechargeLegendKingdomCell:onTouchEnded(x, y)
    if touchInside(self.ui.m_picTouch, x, y) then
        cclog("RechargeLegendKingdomCell:onTouchEnded %s",self.m_info.personal)
        local contentDialog = tostring(9200744 + (self.m_level or 0))
        local content = getLang(contentDialog,self.m_info.personal)
        CCCommonUtilsForLua:call("flyText",  content)
    end
end

function RechargeLegendKingdomCell:showLibaoDetail( pLibao, spec_item )
    local view = Drequire("game.RechargeLegendKingdom.KingdomLibaoDetailView"):create(pLibao.item,pLibao.gold_doller,spec_item)
    PopupViewController:addPopupView(view)
end


function RechargeLegendKingdomCell:makeBigSellIcon( icon )
    local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
    if view then 
        view.onTouchBegan = function (  )
            return false
        end

        local spr = CCLoadSprite:call("createSprite", icon)
        view:showOldBtnIcon(false)
        view:setNewBtnBgIcon(spr)
        view.m_nodeNewIcon:setScale(0.8)
    end
    return view
end

return RechargeLegendKingdomCell
