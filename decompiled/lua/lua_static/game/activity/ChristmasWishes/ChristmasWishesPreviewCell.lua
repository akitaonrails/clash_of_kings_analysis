local ChristmasWishesPreviewCell = class("ChristmasWishesPreviewCell", cc.TableViewCell)

function ChristmasWishesPreviewCell:create(listNode)
    local cell = ChristmasWishesPreviewCell.new(listNode)
    Drequire("game.activity.ChristmasWishes.ChristmasWishesPreviewCell_ui"):create(cell, 0)
    return cell
end

function ChristmasWishesPreviewCell:ctor(listNode)
    self.listNode = listNode

    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end

function ChristmasWishesPreviewCell:refreshCell(rwdData, selectCb, isShowNum)
    -- utils.dump(rwdData,"ChristmasWishesPreviewCell:refreshCell")
    self.rwdData = rwdData
    self.selectCb = selectCb
    self.ui.m_itemNode:removeAllChildren()
    self.ui.m_perText:setVisible(true)

    local goodstype = tonumber(self.rwdData.goodsType) - 1
    LibaoCommonFunc.createDataItemTouchNode(
        {
            itemData = {
                            type = goodstype,
                            itemId = self.rwdData.goodsId,
                            num = self.rwdData.goodsNum,
                        },
            iconNode = self.ui.m_itemNode,
            iconSize = 94,
            numLabel = self.ui.m_perText,
            -- nameWithNum = true,
            beTouch = true,
        }
    )

    self.ui.m_completed:setVisible(false)
    if not isShowNum and self.rwdData.rate then 
        self.ui.m_perText:setString(self.rwdData.rate .. "%")
    end
    if string:isNilOrEmpty(self.rwdData.lotteryLimit) or self.rwdData.lotteryLimit == "-1" then
        self.ui.m_LimitNode:setVisible(false)
    else
        if self.rwdData.lastGambleNum == "0" then
            self.ui.m_LimitNode:setVisible(false)
            self.ui.m_perText:setVisible(false)
            self.ui.m_completed:setVisible(true)
        else
            self.ui.m_LimitNode:setVisible(true)
            self.ui.m_limitTxt:setString("Limit:" .. self.rwdData.lastGambleNum)
        end
    end
end

return ChristmasWishesPreviewCell