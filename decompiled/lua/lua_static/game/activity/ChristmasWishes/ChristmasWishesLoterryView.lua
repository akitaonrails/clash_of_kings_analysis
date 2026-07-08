-- @Author:fenghaibin 
-- @Date: 2019-12-6
-- @Description: 圣诞祝福-圣诞祝福tab

local ChristmasWishesLoterryView = class("ChristmasWishesLoterryView", function() return cc.Layer:create() end)

local shopMallCtrl = require("game.shop.ShopMallController")

local loterryNum1 = 1
local loterryNum2 = 5

function ChristmasWishesLoterryView:create(data)
    local view = ChristmasWishesLoterryView.new()
    Drequire("game.activity.ChristmasWishes.ChristmasWishesLoterryView_ui"):create(view, 0)
    view.ctl = require("game.activity.ChristmasWishes.ChristmasWishesController").getInstance()
    if view:initView(data) then 
        return view 
    end
end

function ChristmasWishesLoterryView:initView(data)
    self.m_data = data
    self:requestServerTicketId()

    self.ui.m_previewLabel:setString(getLang("350405"))
    self.ui.m_lotteryFreeCostNum1:setString("X" .. loterryNum1)
    self.ui.m_lotteryFreeCostNum2:setString("X" .. loterryNum2)
    self.ui.m_btnFreeLotOneLabel:setString(getLang("9461241", loterryNum1))
    self.ui.m_btnFreeLotTenLabel:setString(getLang("9461241", loterryNum2))
    self.ui.m_lotteryCostNum1:setString("X" .. loterryNum1)
    self.ui.m_lotteryCostNum2:setString("X" .. loterryNum2)
    self.ui.m_btnLotOneLabel:setString(getLang("9461241", loterryNum1))
    self.ui.m_btnLotTenLabel:setString(getLang("9461241", loterryNum2))

    local winsize = cc.Director:getInstance():getIFWinSize()
    local rate = winsize.width/winsize.height
    if rate > 0.6 then
        self.ui.m_bottomNode:setPositionY(self.ui.m_bottomNode:getPositionY() + 280)
        self.ui.m_nodeSpeedUp:setPositionY(self.ui.m_nodeSpeedUp:getPositionY() + 280)
        self.ui.m_bottomBGNode:setPositionY(self.ui.m_bottomBGNode:getPositionY() + 280)
    end

    self:initAnimAndParNode()
    self:refreshView()
    return true
end

--特殊特效动画在这里添加
function ChristmasWishesLoterryView:initAnimAndParNode( )
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. "skinparticle/ChristmasWishes_face.json"
    local atlas = rootPath .. "sk_ChristmasWishes_face.atlas"
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
        self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
        if self.animationObj then
            self.ui.m_AnimNode:addChild(self.animationObj)
        end
    end

    local par1 = ParticleController:call("createParticle", "zhufulizi1")
    self.ui.m_ParNode1:addChild(par1)
    local par2 = ParticleController:call("createParticle", "zhufulizi2")
    self.ui.m_ParNode1:addChild(par2)
    local par3 = ParticleController:call("createParticle", "zhufulizi3")
    self.ui.m_ParNode2:addChild(par3)
end

function ChristmasWishesLoterryView:showFunc()
    if self.animationObj then
        self.playAnimation = true
        self.animationObj:setAnimation(0, "animation", false)
    end
end

function ChristmasWishesLoterryView:refreshView()
    self.ui.m_NumLabel1:setString(getLang("9461247", tostring(self:getItemCountbyType(_LOTERRY_TYPE_FREE))))
    self.ui.m_NumLabel2:setString(getLang("9461255", tostring(self:getItemCountbyType(_LOTERRY_TYPE_RECHARGE))))
    -- self.ui.m_NumLabel2:setString(getLang("9461247", tostring(self:getItemCountbyType(_LOTERRY_TYPE_RECHARGE))))
end

function ChristmasWishesLoterryView:getItemCountbyType( lottery_type )
    local _,info1 = utils.getItemNameByItemId(self.ctl:getCurGoodsId(lottery_type))
    return info1 and info1:call("getCNT") or 0
end

function ChristmasWishesLoterryView:onEnter()
    registerScriptObserver(self, self.refreshView, "ChristmasWishesLottery_refresh")
    shopMallCtrl.getAfterBuyTicketEvent():add(self.refreshView,self)
end

function ChristmasWishesLoterryView:onExit()
    unregisterScriptObserver(self, "ChristmasWishesLottery_refresh")
    shopMallCtrl.getAfterBuyTicketEvent():remove(self.refreshView,self)
end

function ChristmasWishesLoterryView:onLotteryFreeBtn1( )
    if self:checkMoneyEnoughToDraw(_LOTERRY_TYPE_FREE, loterryNum1) then
        self:requestLottery(_LOTERRY_TYPE_FREE, loterryNum1)
    else
        LuaController:flyHint("", "", getLang("9711429"))
    end
end

function ChristmasWishesLoterryView:onLotteryFreeBtn2( )
    if self:checkMoneyEnoughToDraw(_LOTERRY_TYPE_FREE, loterryNum2) then
        self:requestLottery(_LOTERRY_TYPE_FREE, loterryNum2)
    else
        LuaController:flyHint("", "", getLang("9711429"))
    end
end

function ChristmasWishesLoterryView:onLotteryBtn1( )
    if self:checkMoneyEnoughToDraw(_LOTERRY_TYPE_RECHARGE, loterryNum1) then
        self:requestLottery(_LOTERRY_TYPE_RECHARGE, loterryNum1)
    end
end

function ChristmasWishesLoterryView:onLotteryBtn2( )
    if self:checkMoneyEnoughToDraw(_LOTERRY_TYPE_RECHARGE, loterryNum2) then
        self:requestLottery(_LOTERRY_TYPE_RECHARGE, loterryNum2)
    end
end

function ChristmasWishesLoterryView:requestLottery(lottery_type, lottery_num)
    if self.playAnimation then return end
    if not self.isSpeedUp and self.animationObj then
        self.animationObj:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
        local function CallBack(event)
            if event.animation == "animation" and event.type == "complete" then 
                self.ctl:reqLottery(self.ctl:getCurGoodsId(lottery_type),lottery_num)
                self.playAnimation = false
            end
        end
        self.animationObj:registerSpineEventHandler(CallBack, spEventType.SP_ANIMATION_COMPLETE)
        self:showFunc()
    else
        self.ctl:reqLottery(self.ctl:getCurGoodsId(lottery_type),lottery_num)
    end
end

function ChristmasWishesLoterryView:onClickRewardPreview( )
    self.ctl.m_openPreviewEvent:add(self.openPreview,self)
    self.ctl:requestInfo()
end

function ChristmasWishesLoterryView:openPreview( )
    if self.ctl:getIsOnRewardPool() then
        local rwdData = self.ctl:getRewards()
        if rwdData then
            local view = Drequire("game.activity.ChristmasWishes.ChristmasWishesPreview"):create(rwdData)
            PopupViewController:addPopupView(view)
        end
    end
    self.ctl.m_openPreviewEvent:remove(self.openPreview,self)
end

function ChristmasWishesLoterryView:onClickBtnQuickFinish()
    if self.isSpeedUp then
        self.ui.m_speedParticeNode:removeAllChildren()
        self.isSpeedUp = false
    else
        local particle1 = ParticleController:call("createParticle", "speedBtn")
        self.ui.m_speedParticeNode:addChild(particle1)
        self.isSpeedUp = true
    end
    -- self:playAniEnd()
end

function ChristmasWishesLoterryView:requestServerTicketId(  )
    if self.ctl:isTicketOpen() then
        local ShopMallController = require("game.shop.ShopMallController")
        ShopMallController.showBuyTicketView(self:tellIdLotteryType(self.ctl:getCurGoodsId(_LOTERRY_TYPE_RECHARGE)),function ( tbl )
            if tbl and tbl.goodsArray then
                -- utils.dump(tbl,"ChristmasWishesLoterryView:requestServerTicketId")
                local p_arr = string.splitNSep(tbl.goodsArray[1].numPrice,"|;")
                self.m_baseDiamondPrice = p_arr and p_arr[1] and tonumber(p_arr[1][2]) or 1
            end
        end)
    end
end

function ChristmasWishesLoterryView:checkMoneyEnoughToDraw(type, times)
    local costMoney = times
    -- local costMoney = 100000000
    local hasMoney = 0
    local currId = self.ctl:getCurGoodsId(type)
    if currId then
        local lotteryType = self:tellIdLotteryType(currId)
        -- cclog("checkMoneyEnoughToDraw %s %s",currId,lotteryType)
        if lotteryType and tonumber(lotteryType) then
            local _,info = utils.getItemNameByItemId(currId)
            hasMoney = info and info:call("getCNT") or 0
            if costMoney > hasMoney then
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
                return false
            else
                return true
            end
        else
            local _,info = utils.getItemNameByItemId(currId)
            hasMoney = info and info:call("getCNT") or 0
            if costMoney > hasMoney then
                return false
            else
                return true
            end
        end
    end
end

function ChristmasWishesLoterryView:getExChangeDiamondPrice()
    return self.m_baseDiamondPrice or 1
end

function ChristmasWishesLoterryView:tellIdLotteryType( id )
    if id == "36002364" then --圣诞礼盒
        return 10
    end
    return nil
end

return ChristmasWishesLoterryView