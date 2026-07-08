-- @Author:fenghaibin 
-- @Date: 2020-07-15
-- @Description: 神秘宝箱详细信息页面CELL
local MysteryBoxRwdListCell = class("MysteryBoxRwdListCell", cc.TableViewCell)
local MysteryBoxRwdListNode = class("MysteryBoxRwdListNode", cc.Layer)
function MysteryBoxRwdListCell:create(cellSize)
    local cell = MysteryBoxRwdListCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"MysteryBoxRwdListCell.ccbi",0,cellSize,true,{"onInfoBtnClick"})
    return cell
end

function MysteryBoxRwdListCell:refreshCell( info, idx )
    self.ui.m_infoBtn:setVisible(false)
    if table.isNilOrEmpty(info) then
        return
    end
    self.m_info = info
    table.sort(info.items, function (a, b)
        return atoi(a.rate) < atoi(b.rate)
    end)
    local itemNum = info.items and #info.items or 0
    self.ui.m_subNode:setPositionY(100 + itemNum * 74)

    local goupInfo = info.goupInfo
    if goupInfo.is_certain == "0" then
        self:prepareRateData()
        local groupRate = goupInfo.group_rate
        if string.isNilOrEmpty(groupRate) then
            local sumRate = 0
            for k,v in ipairs(info.items) do
                sumRate = sumRate + atoi(v.rate)
            end 
            groupRate = tostring(sumRate)
        end
        self.ui.m_titleRateDes:setString(getLang(goupInfo.rate_des, groupRate))
    end
    self.ui.m_titleRateDes:setVisible(goupInfo.is_certain == "0")
    self.ui.m_infoBtn:setVisible(goupInfo.is_certain == "0")
    self.ui.m_titleGrade:setString(getLang(goupInfo.title))
    self.ui.m_titleGrade:setVisible(goupInfo.is_certain == "0")
    self.ui.m_certainTitle:setString(getLang(goupInfo.title))
    self.ui.m_certainTitle:setVisible(goupInfo.is_certain == "1")

    self.ui.m_tableNode:removeAllChildren()
    for k,v in ipairs(info.items) do
        local itemNode = MysteryBoxRwdListNode:create()
        itemNode:setPositionY(k * -74)
        self.ui.m_tableNode:addChild(itemNode)
        local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil, v.item_type, v.item_id)
        local itemData = {
            type = item_cp:getRewardType(),
            value = {
                itemId = v.item_id,
                num = v.num,
            },
        }
        itemNode:refresh(itemData)
    end
end

function MysteryBoxRwdListCell:prepareRateData( )
    self.rwdData = {}
    if not table.isNilOrEmpty(self.m_info.items) then
        for i,v in ipairs(self.m_info.items) do
            local rwdItm = {}
            local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil, v.item_type, v.item_id)
            rwdItm.type = item_cp:getRewardType()
            rwdItm.value = {}
            rwdItm.value.rate = string.format("%.2f",tonumber(v.rate))
            rwdItm.value.itemId = v.item_id
            rwdItm.value.num = v.num
            table.insert(self.rwdData, rwdItm)
        end
    end
end

function MysteryBoxRwdListCell:onInfoBtnClick()
    if not table.isNilOrEmpty(self.rwdData) then
        local view = Drequire("game.MysteryBox.MysteryBoxRateView"):create(self.rwdData,100)
        PopupViewController:addPopupView(view)
    end
end

function MysteryBoxRwdListNode:create()
    local node = MysteryBoxRwdListNode.new()
    utils.getExtendClass( "Template_ui" ):create(node,"NewbeeCastlePopupCell.ccbi",0,nil,true,nil)
    return node
end

function MysteryBoxRwdListNode:refresh( info )
    if table.isNilOrEmpty(info) then
        return
    end
    LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconNode, 55, self.ui.m_nameLabel, self.ui.m_numLabel, nil, true)
end

return MysteryBoxRwdListCell