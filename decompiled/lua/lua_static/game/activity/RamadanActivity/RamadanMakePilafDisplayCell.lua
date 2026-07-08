local RamadanMakePilafDisplayCell =
    class(
    "RamadanMakePilafDisplayCell",
    function()
        return cc.Layer:create()
    end
)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function RamadanMakePilafDisplayCell:create()
    local view = RamadanMakePilafDisplayCell.new()
    Drequire("game.activity.RamadanActivity.RamadanMakePilafDisplayCell_ui"):create(view, 0)
    view.controller = require("game.activity.RamadanActivity.FestivalActMakeDumplingsCtr").getInstance()
    return view
end

function RamadanMakePilafDisplayCell:refreshCell(info, idx)
    dump(info, "RamadanMakePilafDisplayCell:refreshCell")
    self.info = info
    local index = 1
    self.ui.m_score:setString(getLang("650037", math.ceil(100 * (60 - info.score) / 60)))
    local itemData = {type = 0, itemId = gtblGoodsId.fakePilaf, num = 1}
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_itemNode, 118, nil, nil, nil, false)
    local bg = self.ui.m_itemNode:getChildByTag(100)
    if bg then
        bg:setVisible(false)
    end
    for k, v in pairs(info.tblGoodsUsed) do
        local node = self.ui["m_iconSpNode" .. index]
        local label = self.ui["m_iconNumLabel" .. index]
        node:removeAllChildren()
        local itemData = {}
        itemData.type = 0
        itemData.itemId = tonumber(k)
        itemData.desScale = 1
        itemData.num = tonumber(v)
        LibaoCommonFunc.createItemInfoShow(itemData, node, 88, nil, label, nil, true)
        index = index + 1
    end
    self.ui.m_titleLabel:setString(info.rwdDesc)
    local levelPicData = self.controller:getLevelPic(info.score)
    self.ui.m_nodeDumpling:setVisible(levelPicData ~= nil)
    if levelPicData then
        self.ui.m_nodeLevel:removeAllChildren()         
        self.ui.m_nodeLevel:addChild(CCLoadSprite:call("createSprite",levelPicData[4]))
        --self.ui.m_nodeLevel:setScale(0.3)
        self.ui.m_score:setVisible(false)
    end
    self.ui.m_btnCopy:setVisible(false)
end
function RamadanMakePilafDisplayCell:onClickCopy()
   
    if self.info.tblGoodsUsed then
       
        cc.UserDefault:getInstance():setStringForKey( self.controller.localRecipeStr, self.controller:convertToRecipeStr(self.info.tblGoodsUsed))
       
        for k, v in pairs(self.info.tblGoodsUsed) do
            self.controller.itemRecipeData[k] = tonumber(v)
        end
        CCSafeNotificationCenter:postNotification("festivalview.data")
    end
end

return RamadanMakePilafDisplayCell
