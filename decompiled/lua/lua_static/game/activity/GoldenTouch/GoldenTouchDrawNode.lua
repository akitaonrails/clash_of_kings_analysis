-- @Author:fenghaibin 
-- @Date: 2021-03-25
-- @Description: 点石成金 抽奖node

local GoldenTouchDrawNode = class("GoldenTouchDrawNode", function()
    return cc.Layer:create() 
end)

function GoldenTouchDrawNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"GoldenTouchDrawNode.ccbi",0,nil,true,
    {'onChooseBtn'})
end

function GoldenTouchDrawNode:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.GoldenTouch.GoldenTouchMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function GoldenTouchDrawNode:refresh(param)
    local isChoose = param.isChoose
    self.ui.m_chooseBtn:setEnabled(not not isChoose)
    local itemId = param.itemId
    if not string.isNilOrEmpty(itemId)  then
        self.ui.m_PlusIcon:setVisible(false)
        local goods_icon = utils.makeGoodsIcon(itemId,1,nil,{"icon_kuang.png",
        120,1,{cc.c3b(255, 255, 255),20} })
        goods_icon.m_nameTxt:setVisible(false)
        goods_icon.m_icong_bg:setVisible(false)
        goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG):setVisible(false)
        self.ui.m_iconRoot:removeAllChildren()
        self.ui.m_iconRoot:addChild(goods_icon)
    elseif isChoose then
        self.ui.m_PlusIcon:setVisible(true)
    end
    local allItems = param.allItems
    if not string.isNilOrEmpty(allItems) then
        self.m_itemDataList = {}
        for k,v in ipairs(allItems) do
            local itemData = {
                id = v,
                goodsType = '1',
                goodsId = v,
                goodsNum = 1,
            }
            table.insert(self.m_itemDataList, itemData)
        end
    end
    self.m_isShowChoose = isChoose
    self.m_itemId = itemId
end

function GoldenTouchDrawNode:onChooseBtn()
	if self.m_isShowChoose then
		local function callback( id )
			self:getMgrIns():reqChooseOwn(id)
		end
		local viewClass = Drequire("game.activity.LuckyRoulette.LuckyRouletteChooseView")
		local view = viewClass:create(self.m_itemDataList, self.m_itemId, callback)
        view.ui.m_titleTxt:setString(getLang( "52145672" )) 
		PopupViewController:addPopupView(view)
	end
end

return GoldenTouchDrawNode