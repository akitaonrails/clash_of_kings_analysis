-- @Author:fenghaibin 
-- @Date: 2020-02-03
-- @Description: 情人节主题祝福-节日祝福tab

-- local superClass = require("game.activity.ChristmasWishes.ChristmasWishesLoterryView")
local ValentinesDayWishesLoterryView = class("ValentinesDayWishesLoterryView", function() return cc.Layer:create() end)
local shopMallCtrl = require("game.shop.ShopMallController")

local loterryNum1 = 1
local loterryNum2 = 10

function ValentinesDayWishesLoterryView:create()
    local view = ValentinesDayWishesLoterryView.new()
    Drequire("game.activity.ValentinesDayWishes.ValentinesDayWishesLoterryView_ui"):create(view, 0)
    view.ctl = require("game.activity.ValentinesDayWishes.ValentinesDayWishesController").getInstance()
    if view:initView(data) then 
        return view 
    end
end

function ValentinesDayWishesLoterryView:initView()
    self:requestServerTicketId()

    self.rwdItemsPosTbl = {
        {0, 80},
        {0, -100},
        {-150, 200},
        {150, 200},
        {-210, 80},
        {210, 80},
        {-210, -40},
        {210, -40},
        {-210, -160},
        {210, -160},
    }

    self:initAnimAndParNode()
    self:refreshView()
    return true
end

--特殊特效动画在这里添加
function ValentinesDayWishesLoterryView:initAnimAndParNode( )
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. "skinparticle/ChristmasWishes_face.json"
    local atlas = rootPath .. "sk_ChristmasWishes_face.atlas"
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        self.animationObj1 = IFSkeletonAnimation:call("create", json, atlas)
        self.animationObj2 = IFSkeletonAnimation:call("create", json, atlas)
        if self.animationObj1 and self.animationObj1 then
            self.animationObj1:setAnimation(0, "animation", true)
            self.animationObj2:setAnimation(0, "animation", true)
            self.ui.m_AnimNode1:removeAllChildren()
            self.ui.m_AnimNode2:removeAllChildren()
            self.ui.m_AnimNode1:addChild(self.animationObj1)
            self.ui.m_AnimNode2:addChild(self.animationObj2)
        end
    end
end

function ValentinesDayWishesLoterryView:refreshView()
    self.rwdData = self.ctl:getRewards()
    self:prepareData()

    self.m_freeStarNum = self:getItemCountbyType(_LOTERRY_TYPE_FREE)
    self.m_chargeStarNum = self:getItemCountbyType(_LOTERRY_TYPE_RECHARGE)
    self.totalStarNum = self.m_freeStarNum + self.m_chargeStarNum
    self.ui.m_NumLabel1:setString(getLang("9461247", tostring(self.totalStarNum)))

    if self.m_freeStarNum > 0 then
        self.loterryType = _LOTERRY_TYPE_FREE
        self.m_multiLoterryNum = self.m_freeStarNum < loterryNum2 and self.m_freeStarNum or loterryNum2
    elseif self.totalStarNum == 0 then
        self.loterryType = _LOTERRY_TYPE_RECHARGE
        self.m_multiLoterryNum = loterryNum2
    else
        self.loterryType = _LOTERRY_TYPE_RECHARGE
        self.m_multiLoterryNum = self.m_chargeStarNum < loterryNum2 and self.m_chargeStarNum or loterryNum2
    end

    self.m_GambleRwdNum = self.ctl:getGambleRwdLeftNum()
    -- cclog("refreshView~~~~ %s %s",self.m_GambleRwdNum, self.m_multiLoterryNum)
    if self.m_GambleRwdNum == 0 then
        self.ui.m_LotteryBtn1:setEnabled(false)
        self.ui.m_LotteryBtn2:setEnabled(false)
    else
        self.ui.m_LotteryBtn1:setEnabled(true)
        self.ui.m_LotteryBtn2:setEnabled(true)
        self.m_multiLoterryNum = self.m_GambleRwdNum>self.m_multiLoterryNum and self.m_multiLoterryNum or self.m_GambleRwdNum
    end

    self.ui.m_lotteryCostNum1:setString("X" .. loterryNum1)
    self.ui.m_lotteryCostNum2:setString("X" .. self.m_multiLoterryNum)
    self.ui.m_btnLotLabel1:setString(getLang("9461241", loterryNum1))
    self.ui.m_btnLotLabel2:setString(getLang("9461241", self.m_multiLoterryNum))

    self:refreshRwdItems()
end

function ValentinesDayWishesLoterryView:prepareData( )
    if not table.isNilOrEmpty(self.rwdData) then
        local total = 0
        for i,v in ipairs(self.rwdData) do
            total = total + tonumber(v.power)
        end        
        for i,v in ipairs(self.rwdData) do
            v.type = 7
            v.value = {}
            v.value.rate = string.format("%.2f",tonumber(v.power) / total * 100)
            v.value.itemId = v.goodsId
            v.value.num = v.goodsNum
        end
    end
end

function ValentinesDayWishesLoterryView:refreshRwdItems()
    local rwdData = self.ctl:getRewards()
    if rwdData then
        self.rwdItemsTbl = self.rwdItemsTbl or {}
        for i = 1,#self.rwdItemsPosTbl do 
            local cell = self.rwdItemsTbl[i]
            if not cell then 
                cell = Drequire("game.activity.ChristmasWishes.ChristmasWishesPreviewCell"):create(self.ui.m_rwdNode) 
                self.rwdItemsTbl[i] = cell
                cell:setPosition(self.rwdItemsPosTbl[i][1],self.rwdItemsPosTbl[i][2])
                self.ui.m_rwdNode:addChild(cell)
            end
            local function selectCb(itemId)
                return self.selectId == atoi(itemId)
            end
            cell:refreshCell(rwdData[i], selectCb, true)
        end
    end
end

function ValentinesDayWishesLoterryView:getItemCountbyType( lottery_type )
    local _,info1 = utils.getItemNameByItemId(self.ctl:getCurGoodsId(lottery_type))
    return info1 and info1:call("getCNT") or 0
end

function ValentinesDayWishesLoterryView:refreshData()
    self.ctl:requestInfo()
end

function ValentinesDayWishesLoterryView:onEnter()
    registerScriptObserver(self, self.refreshData, "ChristmasWishesLottery_refresh")
    shopMallCtrl.getAfterBuyTicketEvent():add(self.refreshView,self)
    self.ctl.m_refreshViewEvent:add(self.refreshView,self)
end

function ValentinesDayWishesLoterryView:onExit()
    unregisterScriptObserver(self, "ChristmasWishesLottery_refresh")
    shopMallCtrl.getAfterBuyTicketEvent():remove(self.refreshView,self)
    self.ctl.m_refreshViewEvent:remove(self.refreshView,self)
end

function ValentinesDayWishesLoterryView:onLotteryBtn1( )
    if self.totalStarNum > 0 then
        self.ctl:reqLottery(self.ctl:getCurGoodsId(self.loterryType),loterryNum1)
    else
        self:onAddClick()
    end
end

function ValentinesDayWishesLoterryView:onLotteryBtn2( )
    if self.totalStarNum > 0 then
        self.ctl:reqLottery(self.ctl:getCurGoodsId(self.loterryType),self.m_multiLoterryNum)
    else
        self:onAddClick()
    end
end

function ValentinesDayWishesLoterryView:onClickRewardRate()
    if not table.isNilOrEmpty(self.rwdData) then
        local view = Drequire("game.CommonPopup.RewardListRateView"):create(self.rwdData)
        PopupViewController:addPopupView(view)
    end
end

function ValentinesDayWishesLoterryView:requestServerTicketId(  )
    if self.ctl:isTicketOpen() then
        local ShopMallController = require("game.shop.ShopMallController")
        ShopMallController.showBuyTicketView(self:tellIdLotteryType(self.ctl:getCurGoodsId(_LOTERRY_TYPE_RECHARGE)),function ( tbl )
            if tbl and tbl.goodsArray then
                -- utils.dump(tbl,"ValentinesDayWishesLoterryView:requestServerTicketId")
                local p_arr = string.splitNSep(tbl.goodsArray[1].numPrice,"|;")
                self.m_baseDiamondPrice = p_arr and p_arr[1] and tonumber(p_arr[1][2]) or 1
            end
        end)
    end
end

function ValentinesDayWishesLoterryView:onAddClick()
    local currId = self.ctl:getCurGoodsId(_LOTERRY_TYPE_RECHARGE)
    if currId then
        local lotteryType = self:tellIdLotteryType(currId)
        -- cclog("checkMoneyEnoughToDraw %s %s",currId,lotteryType)
        if lotteryType and tonumber(lotteryType) then
            if lotteryType == 10 then
                local myDiamond = PlayerInfoController:getCrystalGold()              
                if myDiamond < self:getExChangeDiamondPrice() then
                    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
                    PopupViewController:call("addPopupView", view)
                else
                    shopMallCtrl.showBuyTicketView(tonumber(lotteryType), function ( tbl )
                        local param = shopMallCtrl.prepareParam(tbl)
                        local tView = Drequire("game.activity.ChristmasWishes.ChristmasWishesStoreBuyTicket"):create(param,tbl)
                        PopupViewController:call("addPopupView", tView)
                    end)
                end
            else
                shopMallCtrl.showBuyTicketView(tonumber(lotteryType), function ( tbl )
                        local param = shopMallCtrl.prepareParam(tbl)
                        local tView = Drequire("game.activity.ChristmasWishes.ChristmasWishesStoreBuyTicket"):create(param,tbl)
                        PopupViewController:call("addPopupView", tView)
                    end)
            end
        end
    end
end

function ValentinesDayWishesLoterryView:getExChangeDiamondPrice()
    return self.m_baseDiamondPrice or 1
end

function ValentinesDayWishesLoterryView:tellIdLotteryType( id )
    if id == "36002364" then
        return 10
    end
    return nil
end

return ValentinesDayWishesLoterryView