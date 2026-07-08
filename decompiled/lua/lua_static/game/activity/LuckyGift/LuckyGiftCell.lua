-- @Author:fenghaibin 
-- @Date: 2021-07-22
-- @Description: 幸运之礼活动 cell

local LuckyGiftCell = class("LuckyGiftCell", cc.TableViewCell)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()

function LuckyGiftCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"LuckyGiftCell.ccbi",0,nil,true,
    {'onClickGet'})
    self:initCell()
end

function LuckyGiftCell:initCell()
    self.payButton =  Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_pLabelPrice ,hideNodeName = "m_pLabelPrice",parent = self.ui})
    self.libalListNodeSize = self.ui.m_iconNode:getContentSize()
end

function LuckyGiftCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.LuckyGift.LuckyGiftMgr").getInstance()
    end
    return self.m_mgrIns
end

function LuckyGiftCell:refreshCell( info, idx )
    if table.isNilOrEmpty(info) then
        return
    end
    self.m_idx = idx
    -- self.ui.m_idxTxt:setString(atoi(idx)+1)
    self.m_info = info
    self.exchangeData = nil
    self.ui.m_iconNode:removeAllChildren()
    if info.type == '1' then
        self:refreshLibaoIcons(info)
    else
        local btnStr = info.isReward == '1' and getLang('682186') or getLang('137702')
      --   CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, btnStr)
         self.ui.m_pLabelPrice:setString(btnStr)
        if self.payButton  then
            self.payButton:setString(btnStr,false)
        end 
        self.ui.m_btnGet:setEnabled(info.isReward == '0')
        local rwdData = self:getMgrIns():getRewards(info.reward)
        self:createIcons(rwdData.data, self.ui.m_iconNode, self.libalListNodeSize)
    end

    local idxSpr = math.mod(atoi(idx),3) + 2
    local sprStr = table.concat({'LuckyGift_0', idxSpr, '.png'})
    local sf = utils.getSafeSpriteFrame(sprStr,"LuckyGift_02.png")
	self.ui.m_sprBg:setSpriteFrame(sf)

    local curIdx =  self:getMgrIns():getCurIdx()
    self.ui.m_lockSpr:setVisible(self.m_idx > (curIdx - 1))
end

function LuckyGiftCell:createIcons(rwdData, rootNode, nodeOriSize)
	local iconWidth = 75
	local iconCellWidth = 90
	local rewardNum = #rwdData
	local c_w = rewardNum * iconCellWidth
	local width = math.min(nodeOriSize.width,c_w)
	rootNode:removeAllChildren()
	local rwdIcons = utils.getMultiRewardNode(rwdData,{width,"icon_kuang.png",
    iconWidth,iconCellWidth,1,{cc.c3b(255, 255, 255),18} , 6})
	rootNode:setContentSize(width,nodeOriSize.height)
    rootNode:addChild(rwdIcons)
    local allChildren = rwdIcons:getContainer():getChildren()
    for _,v in ipairs(allChildren) do
        local bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
        bg:setContentSize(cc.size(iconCellWidth, iconCellWidth / 4))
        bg:setScaleX(-1)
        bg:setAnchorPoint(ccp(1, 0))
        bg:setColor(cc.c3b(0,0,0))
        bg:setPosition(ccp(-iconCellWidth / 2 - 8, -iconCellWidth / 2 + 8))
        v.m_sprNode:addChild(bg)
    end
end

function LuckyGiftCell:refreshLibaoIcons(data)
    local libaoId = data.reward
    local itemData = LiBaoController.getInstance():getGoldExchangeItemById(libaoId)
    local isCanBuy = false
    if table.isNilOrEmpty(itemData) then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang('5600250') )
        if self.payButton  then
            self.payButton:setVisible(false)
        end
        self.ui.m_btnGet:setEnabled(false)
    else
        isCanBuy = true
        self.exchangeData = itemData
        local newPrice = LuaController:call("getDollarString", itemData.dollar, itemData.product_id)
        local btnStr = data.isReward == '1' and getLang('169108') or newPrice

        if data.isReward == '1' then 
         --   CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, btnStr)
            self.ui.m_pLabelPrice:setString(btnStr)
            if self.payButton  then
                self.payButton:setString(btnStr,false)
            end
        else
            self.ui.m_pLabelPrice:setString(btnStr)
            if self.payButton  then
                self.payButton:setString( math.ceil(tonumber(itemData.dollar or 0)))
            
            end
        end 
     --   CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, btnStr)
        self.ui.m_btnGet:setEnabled(data.isReward == '0')
        -- -- 显示折扣比率
        -- self.ui.m_percentLabel:setString(itemData.percent.."%")
        local p_arr = string.splitNSep( itemData.item, "|;" )
        table.reverse(p_arr)
        local itemBlingNum = 0
        if itemData.para3 then 
            itemBlingNum = tonumber(itemData.para3) 
        end
        local itemsData = {}
        for k,v in ipairs(p_arr) do
            local isItemBling = false
            if itemBlingNum and k <= itemBlingNum then 
                isItemBling = true
            end
            local data = {
                type = v[3] or "7",
                value = {
                    id = v[1],
                    num = v[2] or "1"
                }
            }
            table.insert(itemsData,data)
        end
        self:createIcons(itemsData, self.ui.m_iconNode, self.libalListNodeSize)
    end
end

function LuckyGiftCell:onClickGet()
    local curIdx =  self:getMgrIns():getCurIdx()
    if curIdx ~= (self.m_idx + 1) then
        LuaController:flyHint("","",getLang("6000028")) --6000028=未解锁
        return
    end
    if self.m_info.type == '1' then
        if not table.isNilOrEmpty(self.exchangeData) then
            LiBaoController.getInstance():callPayment(self.exchangeData.id)
        end
    else
        self:getMgrIns():reqRwdData(self.m_info.index)
    end
end

return LuckyGiftCell