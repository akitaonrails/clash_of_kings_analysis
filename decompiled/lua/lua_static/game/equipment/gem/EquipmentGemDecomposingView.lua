local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

local EquipmentGemDecomposingView = class("EquipmentGemDecomposingView", PopupBaseView)

function EquipmentGemDecomposingView:create(uuid, refine) 
    local view = EquipmentGemDecomposingView.new()
    Drequire("game.equipment.gem.EquipmentGemDecomposingView_ui"):create(view, 1)
    if view:initView(uuid, refine) == false then
        return nil
    end
    return view
end

function EquipmentGemDecomposingView:initView(uuid, view)
    self.m_view = view
    self.decomposeUuids = uuid
    local effect6668 = CCCommonUtilsForLua:call("getEffectValueByNum", 6668)
    local array = string.split(uuid,";")
    local data_exp = {}
    for i,v in ipairs(array) do
        local gem_data = EquipmentGemController:getGemInfoByUuid(v)
        local refine = string.split(gem_data.refine,";")
        if not data_exp[refine[1]] then
            data_exp[refine[1]] = 0
        end
        data_exp[refine[1]] = data_exp[refine[1]]  +  math.floor(atoi(refine[2]) * (effect6668+100) / 100)
        local item_id = CCCommonUtilsForLua:call("getPropByIdGroup","gem",gem_data.id,"decompose_item")
        if item_id then
            local rate = atoi(CCCommonUtilsForLua:call("getPropByIdGroup","gem",gem_data.id,"decompose_rate"))
            if not data_exp[item_id] then
                data_exp[item_id] = 0
            end
            local exp = EquipmentGemController:getCostExp(gem_data)
            data_exp[item_id] = data_exp[item_id] + math.ceil(exp * rate)
        end
    end
    self.m_listData = {}
    for k, v in pairs(data_exp) do
        if v > 0 then
            table.insert(self.m_listData, {
                id = k,
                num = v
            })
        end
    end

    local func1 = function (tab, idx)
        return 95, 85
    end

    local func2 = function (tab, idx)
        local cell = tab:dequeueCell()
        if not cell then
            cell = Drequire("game.equipment.gem.EquipmentGemDecomposingViewCell"):create()
        end
        cell:refreshCell(self.m_listData[idx+1], idx)
        return cell
    end

    local func3 = function (tab, idx)
        return #self.m_listData
    end

    local size = self.ui.m_itemList:getContentSize()
    local size1 = self.ui.m_itemList:getContentSize()
    if #self.m_listData < 4 then
        size.width = size.width * (#self.m_listData / 4)
    end
    self.ui.m_itemList:setContentSize(size)

    self.m_tableView = cc.TableView:create(self.ui.m_itemList:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(func1, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(func2, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(func3, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    -- if size.width ~= size1.width then
    --     self.m_tableView:setPosition(cc.p(0, size.height/2))
    -- end
    self.ui.m_itemList:addChild(self.m_tableView)  
    self.m_tableView:reloadData()
    return true
end

function EquipmentGemDecomposingView:onCloseClick()
    self:closeSelf()
end

function EquipmentGemDecomposingView:onDecomposingClick()
    self.m_view:decomposeConfirm()
    -- EquipmentGemController:reqDecompose(self.decomposeUuids)
    self:closeSelf()
end

return EquipmentGemDecomposingView