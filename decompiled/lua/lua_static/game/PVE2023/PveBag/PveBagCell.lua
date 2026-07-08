---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 背包视图类Cell
---------------------------------------------------------------------------------------------
local PveBagCell = class("PveBagCell", cc.TableViewCell)
local EquipUitls = PveEquipmentMgr.getInstance():getEquipUtils()
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBagCell:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"PveEquipmentBagCell.ccbi",0,viewSize,true,{
        'onClickSelect'
    })
    self.ui.m_selectBaseNode:setVisible(false)
    self.ui.m_btnSelect:setSwallowsTouches(false)
end
---------------------------------------------------------------------------------------------
-- refreshCell -- 刷新数据
---------------------------------------------------------------------------------------------
function PveBagCell:refreshCell(info, idx)
    self:setVisible(info.itemId ~= 0)
    if  info.itemId  == 0 then
        return
    end
    self.m_info = info
    self.m_idx = idx
    self.m_parentIns = info.parentIns
    self.ui.m_btnSelect:setEnabled(true)
    self.ui.m_itemNode:removeAllChildren()
    self.ui.m_perText:setString('')
    self.ui.m_newRoot:setVisible(false)
    self.ui.m_selectBaseNode:setVisible(false)
    self.ui.m_selectSpr:setVisible(false)
    self.ui.m_chText:setString('')
    if info.itemId == -1 then
        self.ui.m_btnSelect:setEnabled(false)
        return
    elseif info.isNew then
        self.ui.m_newRoot:setVisible(true)
        local curLanguage = LocalController:call("getLanguageFileName")
        local frameName = curLanguage == "zh_CN" and "cn_newicon.png" or "NewProp_2.png"
        local sprFrame = utils.getSafeSpriteFrame(frameName,"blankFrame.png")
        self.ui.m_sprNewIcon:setDisplayFrame(sprFrame)
        self.ui.m_sprNewIcon1:setDisplayFrame(sprFrame)
    end
       --信息道具 不可锁定 不可丢弃 数量一直显示是1
    local isInfoItem = CCCommonUtilsForLua:call("getPropById", tostring(info.itemId), "type") == "97"
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(info.itemId))
    local limitTime = tinfo and tonumber(tinfo:getProperty("limitTime"))/1000 or 0
    local itemData = {
        type = 0,
        itemId = info.itemId,
        num = isInfoItem and 1 or utils.getItemNum(info.itemId),
        txtBg = true,
        isBling = limitTime > 0
    }
    LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_itemNode, 90, nil, self.ui.m_perText)

    self.isInfoItem = isInfoItem
    self.itemData = itemData
    if not self.m_parentIns:checkInNormalMode() 
    and not self.isInfoItem then
        
        self.ui.m_selectBaseNode:setVisible(true)
        self.ui.m_selectSpr:setVisible(false)
        self.ui.m_selectBaseNode:setPositionY(90)

        local selectedItem = self.m_parentIns:getSelectItem(itemData)
        if not table.isNilOrEmpty(selectedItem) == true then
            self:setData(selectedItem)
        end
    end
end
---------------------------------------------------------------------------------------------
-- setData -- 设置函数
---------------------------------------------------------------------------------------------
function PveBagCell:setData(itemData)
    self.tmpItemData = itemData
    self.m_parentIns:addDiscardSelect(itemData)
    local isSelected = self.m_parentIns:checkInSelect(itemData)
    self.ui.m_perText:setVisible(not isSelected)
    self.ui.m_chText:setVisible(isSelected)
    self.ui.m_chText:setString(isSelected and itemData.num or "")
    self.ui.m_selectSpr:setVisible(isSelected)
end
---------------------------------------------------------------------------------------------
-- onClickSelect -- 选中按钮点击
---------------------------------------------------------------------------------------------
function PveBagCell:onClickSelect()
    if self.m_parentIns:checkInNormalMode() then
        local curPos = self:convertToWorldSpace(cc.p(0,0))
        self.m_parentIns:addInfoLayer(self.m_info, curPos)
    else
        if self.isInfoItem then
            return
        end
        local isSelected = self.m_parentIns:checkInSelect(self.itemData)
        if not isSelected then
            self:popUseItemSelect(self.itemData.itemId)
        else
            local itemData = clone(self.tmpItemData)
            itemData.num = 0
            self:setData(itemData)
        end
    end
end

function PveBagCell:popUseItemSelect( itemId)
    local count = self.itemData.num
    local itemName = getLang(CCCommonUtilsForLua:getPropByIdGroup("goods", tostring(itemId), "name"))
    local  data = {}
      data.itemId = itemId
      data.minNum = math.min(count,1)
      data.maxNum = count
      data.content = "52631094"
      data.itemName = itemName
      data.contentNum = 100 / 1000
      data.btn1Name = getLang("350241")
      data.btn2Name = getLang("9400630")
  
    data.okCallBack = function (num)
        local itemData = clone(self.itemData)
        itemData.num = num
        self:setData(itemData)
        local curView = PopupViewController:call("getCurrentPopupView")  
        PopupViewController:call("removePopupView", curView)
    end
  
    data.cancelCallBack = function ( ... )		
        local curView = PopupViewController:call("getCurrentPopupView")  
        PopupViewController:call("removePopupView", curView)
    end
  
    local view = Drequire("game.FestivalActivities.kingdomTrans.UseItemSelectUI"):create(data)
    PopupViewController:addPopupView(view)     
    
end

return PveBagCell 
