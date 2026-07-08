-- @Author:fenghaibin 
-- @Date: 2021-11-03
-- @Description: 翻倍活动 兑换页
local FlopGiftBuy = class("FlopGiftBuy", cc.Layer)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

function FlopGiftBuy:ctor(params)
    local viewSize = params.viewSize

    
    utils.getExtendClass( "Template_ui" ):create(self,"FlopGiftBuy.ccbi",0,viewSize,true,
    {'onBtnBuy','onBtnRefresh','onBtnSelect1','onBtnSelect2','onBtnSelect3','onBtnOneKey'})
    self:initView(params)
end

function FlopGiftBuy:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.FlopGift.FlopGiftMgr").getInstance()
    end
    return self.m_mgrIns
end

function FlopGiftBuy:initView(params)
    if table.isNilOrEmpty(params) then
        return
    end

    self.m_data = params.data
    self.ui.m_buyDesTxt:setString(getLang('351342'))    --351342=领取
    self.ui.m_refreshDesTxt:setString(getLang('351343'))    --351343=刷新
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOneKeyFlop, getLang("9200698"))
    self:getMgrIns():getEvent('updateView'):add(self.updateView,self)
    self:getMgrIns():getEvent('resetRandom'):add(self.onRandomBack,self)
    self:getMgrIns():getEvent('oneKeyRandomEvent'):add(self.oneKeyRandomBack,self)
    self:resetTicketIcon()
    self:initBuyNodes()
    self:updateView(params.data)
end

function FlopGiftBuy:resetTicketIcon()
	local r = {
        self.ui.m_coinSpr,
		self.ui.m_coinSpr2,
		self.ui.m_coinSpr3,
	}
    local itemId = self:getMgrIns():getTicketId()
	for i,v in ipairs(r) do
		utils.resetItemIcon(v,itemId)
	end
end

function FlopGiftBuy:initBuyNodes()
    self.m_numNodeTbl = {}
    local posTbl = {
        ccp(-200, 150), ccp(-200, 0), ccp(-200, -150),
        ccp(0, 150), ccp(0, 0), ccp(0, -150),
        ccp(200, 150), ccp(200, 0), ccp(200, -150),
    }
    for idx, pos in ipairs(posTbl) do
        local _node = Drequire('game.activity.FlopGift.FlopGiftBuyNode'):create()
        local params = {
            pareIns = self,
            num = self.m_data.multipleNumArray[idx].num,
        }
        _node:refreshCell(params, idx)
        _node:setPosition(pos)
        self.ui.m_baseNode:addChild(_node)
        table.insert(self.m_numNodeTbl, _node)
    end
end

function FlopGiftBuy:getTicketCount()
    local itemId = self:getMgrIns():getTicketId()
    local currComp = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,itemId)
    return currComp:getNum()
end

function FlopGiftBuy:updateView(data, fromRandom)
    if table.isNilOrEmpty(data) then
        return
    end
    self.m_data = data
    self.ui.m_buyCostNum:setString(data.rewardCost)
    self.ui.m_refreshCostNum:setString(data.refreshCost)
    self.ui.m_coinNum:setString(self:getTicketCount())

    local multipleNumArray = data.multipleNumArray
    local notFlopInfo = table.find(multipleNumArray, function(cur)
        return cur.num == '-1'
    end)
    self.ui.m_btnBuy:setEnabled(not notFlopInfo)
    self.ui.m_btnRefresh:setEnabled(not notFlopInfo)

    local canOneKey = self:getMgrIns():checkCanOneKeyFlop()
    self.ui.m_btnOneKeyFlop:setVisible(canOneKey)
    self.ui.m_refreshNode:setVisible(not canOneKey)

    for k,v in ipairs(data.selectedArray) do
        local baseNode = self.ui["m_selectIcon"..v.index]
        local numTxt = self.ui["m_selectText"..v.index]
        baseNode:removeAllChildren()
        if v.rewardId ~= '-1' then
            local selectInfo = self:getMgrIns():getSelectRewardPool(v.rewardId)
            if selectInfo.limit == '-1' or atoi(selectInfo.buyNum) < atoi(selectInfo.limit) then
                local rwd_data = self:getMgrIns():getRewards(v.rewardId)
                local goodsData = rwd_data.data[1]
                LibaoCommonFunc.createRewardItemInfo(goodsData, baseNode, 75)
                baseNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
                if not fromRandom then
                    self:resetSelectRwdNum(atoi(v.index))
                end
            end
        else
            numTxt:setString("?")
        end
        if not fromRandom then
            self:updateColumnInfo(tonumber(v.index))
        end
    end
end

function FlopGiftBuy:updateColumnInfo(select_idx)
    -- 更新列的光效和总的倍数显示
    local parNode = self.ui['m_spePar'..select_idx]
    parNode:removeAllChildren()
    local speNum = self:getMgrIns():getSpecialNum()
    local allMultipleNum, selectNum = self:getMgrIns():getAllMultipleBuyIndex(atoi(select_idx))
    if allMultipleNum >= speNum then
        local Utils = Drequire('game.formationTrain.utils.Utils')
        local tabPars = {
            'LordSuitY_0_rectangle',
            'LordSuitY_2_rectangle'
        }
        for i,v in ipairs(tabPars) do
            local par = Utils.createParticle(v)
            parNode:addChild(par)
        end
    end
    local nodeColumn = self.ui['m_nodeColumn'..select_idx]
    nodeColumn:setVisible(selectNum>0)
    self.ui['m_lblMark'..select_idx]:setString('X')

    local nums = {}
    local num = allMultipleNum
    while num>0 do
        table.insert(nums, num%10)
        num = math.floor(num/10)
    end
    for i = 1, 2 do
        local sprNum = self.ui[table.concat({'m_sprNum',select_idx,'_',i}, '')]
        if nums[i] then
            sprNum:setVisible(true)
            local spriteFrameName = table.concat({"FlopGift_Num0", nums[i], ".png"})
            local picFrame = CCLoadSprite:call("getSF", spriteFrameName)
            if picFrame then
                sprNum:setSpriteFrame(picFrame)
            end
        else
            sprNum:setVisible(false)
        end
    end
    local sprNum = self.ui[table.concat({'m_sprNum',select_idx,'_1'}, '')]
    if #nums>1 then
        sprNum:setPositionX(18)
    else
        sprNum:setPositionX(0)
    end

end

function FlopGiftBuy:resetSelectRwdNum( select_idx )
    local numTxt = self.ui["m_selectText"..select_idx]
    local selectData = self.m_data.selectedArray[select_idx]
    if selectData.rewardId ~= '-1' then
        local rwd_data = self:getMgrIns():getRewards(selectData.rewardId)
        local goodsData = rwd_data.data[1]
        local allMultipleNum = self:getMgrIns():getAllMultipleBuyIndex(atoi(select_idx))
        local numStr = table.concat({'x',atoi(goodsData.value.num) * allMultipleNum})
        numTxt:setString(numStr)
    end
end

function FlopGiftBuy:onRandomBack( params )
    self.m_data = params.data
    if params.idx == 0 then
        local hadSetTbl = {}
        for k,v in ipairs(self.m_numNodeTbl) do
            local select_idx = math.ceil(k/3)
            self:refresFlopNode(k)
            if not hadSetTbl[select_idx] then
                self:runAction(utils.getDelayAction(0.35, function (  )
                    hadSetTbl[select_idx] = true
                    self:showParticle(select_idx)
                    self:resetSelectRwdNum(select_idx)
                    self:updateColumnInfo(select_idx)
                end))
            end
        end
    else
        local select_idx = math.ceil(atoi(params.idx)/3)
        self:refresFlopNode(params.idx)
        self:runAction(utils.getDelayAction(0.35, function (  )
            self:showParticle(select_idx)
            self:resetSelectRwdNum(select_idx)
            self:updateColumnInfo(select_idx)
        end))
    end
    self:updateView(self.m_data, true)
end

function FlopGiftBuy:showParticle( select_idx )
    local selcetParNode = self.ui["m_selcetPar" .. select_idx]
    selcetParNode:removeAllChildren()
    for i=1,8 do
        local par = ParticleController:call("createParticle", "CrownDown_"..i)
        par:setScale(0.5)
        par:setAutoRemoveOnFinish(true)
        selcetParNode:addChild(par)
    end
end

function FlopGiftBuy:refresFlopNode(idx)
    local _node = self.m_numNodeTbl[idx]
    local params = {
        pareIns = self,
        num = self.m_data.multipleNumArray[idx].num,
        runFlop = true,
    }
    _node:runNodeFlop(params)
end

function FlopGiftBuy:onCleanup()
    self:getMgrIns():getEvent('updateView'):remove(self.updateView,self)
    self:getMgrIns():getEvent('resetRandom'):remove(self.onRandomBack,self)
    self:getMgrIns():getEvent('oneKeyRandomEvent'):remove(self.oneKeyRandomBack,self)
end

function FlopGiftBuy:onBtnSelect1(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self:showConfirmView(1)
end

function FlopGiftBuy:onBtnSelect2(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self:showConfirmView(2)
end

function FlopGiftBuy:onBtnSelect3(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self:showConfirmView(3)
end

function FlopGiftBuy:showConfirmView(idx)
    local curSelectInfo = self.m_data.selectedArray[idx]
    local params = {
        rewardPool = self.m_data.rewardPool,
        selectInfo = curSelectInfo,
    }
    local view = Drequire("game.activity.FlopGift.FlopGiftBuyConfirm"):create(params)
    PopupViewController:addPopupView(view)
end

function FlopGiftBuy:onBtnBuy(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local buyCost = atoi(self.m_data.rewardCost)
    local curCount = self:getTicketCount()
    if curCount < buyCost then
        LuaController:flyHint("", "", getLang("9711429"))   --9711429=道具不足
        return
    end
    self:getMgrIns():reqBuyReward( )
end

function FlopGiftBuy:onBtnRefresh(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local refreshCost = atoi(self.m_data.refreshCost)
    local curCount = self:getTicketCount()
    if curCount < refreshCost then
        LuaController:flyHint("", "", getLang("9711429"))   --9711429=道具不足
        return
    end
    self:getMgrIns():reqRadom(0)
end

function FlopGiftBuy:oneKeyRandomBack( data )
    self.m_data = data
    local hadSetTbl = {}
    for k,v in ipairs(self.m_numNodeTbl) do
        local select_idx = math.ceil(k/3)
        if not v.m_curNum then
            self:refresFlopNode(k)
            if not hadSetTbl[select_idx] then
                self:runAction(utils.getDelayAction(0.35, function (  )
                    hadSetTbl[select_idx] = true
                    self:showParticle(select_idx)
                    self:resetSelectRwdNum(select_idx)
                    self:updateColumnInfo(select_idx)
                end))
            end
        end
    end
    self:updateView(self.m_data, true)
end

function FlopGiftBuy:onBtnOneKey(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if not self:getMgrIns():checkAllRewardSelect() then
        -- 351349=请选择要获得的道具
        LuaController:flyHint("","",getLang("351349"))
        return 
    end
    self:getMgrIns():reqOneKeyRadom()
end

return FlopGiftBuy