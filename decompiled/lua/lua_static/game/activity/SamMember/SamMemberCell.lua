-- @Author:fenghaibin 
-- @Date: 2021-09-29
-- @Description: 山姆会员活动 主页面Cell
local SamMemberCell = class("SamMemberCell", cc.TableViewCell)

function SamMemberCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"SamMemberCell.ccbi",0,viewSize,true,
    {'onClickGet'})
end

function SamMemberCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SamMember.SamMemberMgr").getInstance()
    end
    return self.m_mgrIns
end

function SamMemberCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx

    self.ui.m_iconNode:removeAllChildren()
    local shopItem = info.shopItem
    local currComp = utils.getExtendClass( "currencyComponent" ):create(nil,shopItem.payType,shopItem.payItem)
    local picFrame = utils.getSafeSpriteFrame( currComp:getIcon(), "blankFrame.png" )
    if picFrame then
        self.ui.m_coinSpr:setSpriteFrame(picFrame)
    end

    local rwd_data = self:getMgrIns():getRewards(shopItem.rewardId)
    local goodsData = rwd_data.data[1]
    goodsData.isBling = shopItem.special == '1'
    LibaoCommonFunc.createRewardItemInfo(goodsData, self.ui.m_iconNode, 75, 
    nil, self.ui.m_numLabel, nil, true)

    self.ui.m_oldDownPriceLabel:setString(CC_ITOA_K(tonumber(shopItem.originalCost)))
    self.ui.m_newDownPriceLabel:setString(CC_ITOA_K(tonumber(shopItem.cost)))
    self.ui.m_cellBg2:setVisible(info.curTabIdx == 2)
    self.ui.m_cellBg3:setVisible(info.curTabIdx == 3)
    self.ui.m_hotSpr:setVisible(shopItem.hotStatus == '1')
    self.ui.m_btnGet:setEnabled(atoi(shopItem.remainNum) > 0)
    -- 60000016=库存
    local count = atoi(shopItem.remainNum) > 0 and shopItem.remainNum or '0'
    local limitTxt = table.concat({getLang('60000016'), ':', count})
    self.ui.m_limitNum:setString(limitTxt)

    self.m_currComp = currComp
end

function SamMemberCell:onClickGet()
    if self.m_info.shopAllData.hasBuy == '0' then
        LuaController:flyHint("", "", getLang("60000038"))
        return
    end
    local shopEndTime = math.floor(atoi(self.m_info.shopAllData.shopEndTime) / 1000)
    local curTime = getTimeStamp()
    if shopEndTime < curTime then
        LuaController:flyHint("", "", getLang('60000100'))
        return
    end
    local shopItem = self.m_info.shopItem
    local curNum = self.m_currComp:getNum()
    local costNum = tonumber(shopItem.cost)
    if costNum > curNum then
        local currType = shopItem.payType
        if currType == '1' then
            LuaController:flyHint("", "", getLang("E100001"))
        elseif currType == '2' then
            local view = Drequire("game.CommonPopup.ItemGetMethodView"):create("500003")
            PopupViewController:call("addPopupView", view)
        else
            LuaController:flyHint("", "", getLang("145029",self.m_currComp:getName()))
        end
    else
        local rwd_data = self:getMgrIns():getRewards(shopItem.rewardId)
        local cb = function (  )
            self:getMgrIns():reqBuyItem(shopItem.shopId, shopItem.id)
        end
    
        local params = {
            rewardData = rwd_data.data[1],
            originalCost = shopItem.originalCost,
            costNum = shopItem.cost,
            callback = cb,
            currType = shopItem.payType,
            currItem = shopItem.payItem,
        }
        local view = Drequire("game.activity.SamMember.SamMemberConfirm"):create(params)
        PopupViewController:addPopupView(view)
    end
end

return SamMemberCell