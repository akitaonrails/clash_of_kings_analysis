local RamadanMakePilafRecordCell =
    class(
    "RamadanMakePilafRecordCell",
    function()
        return cc.Layer:create()
    end
)
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local MakeController = require("game.FestivalActivities.FestivalActivitiesMakexxxController").getInstance()

function RamadanMakePilafRecordCell:create(idx)
    local ret = RamadanMakePilafRecordCell.new()
    Drequire("game.activity.RamadanActivity.RamadanMakePilafRecordCell_ui"):create(ret)
     ret.controller = require("game.activity.RamadanActivity.FestivalActMakeDumplingsCtr").getInstance()
    return ret
end

function RamadanMakePilafRecordCell:refreshCell(info, idx)
    dump(info, "RamadanMakePilafRecordCell:refreshCell+++")
    self.info = info
    self.ui.m_name:setString(info.senderName)
    self.ui.m_score:setString(getLang("650037", math.ceil(100 * (60 - info.score) / 60)))
    self.ui.m_time:setString(CCCommonUtilsForLua:call("timeStampToDate", info.sendTime/1000))
    local itemData = {type = 0, itemId = gtblGoodsId.fakePilaf, num = 1}
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_itemNode, 118, nil, nil, nil, false)
    local bg = self.ui.m_itemNode:getChildByTag(100)
    if bg then
        bg:setVisible(false)
    end
    local levelPicData = self.controller:getLevelPic(info.score)
    self.ui.m_nodeLevel:removeAllChildren()       
    if levelPicData then
        self.ui.m_nodeLevel:addChild(CCLoadSprite:call("createSprite",levelPicData[4]))
        --self.ui.m_nodeLevel:setScale(0.3)
        self.ui.m_score:setVisible(false)
    end
end

function RamadanMakePilafRecordCell:onClickBtnGive()
    if self.info then
        local view = Drequire("game.activity.RamadanActivity.RamadanMakePilafChooseView"):create(MakeController.actId, self.info.senderUid, self.info.senderName)
        PopupViewController:call("addPopupView", view)
    end
end

return RamadanMakePilafRecordCell
