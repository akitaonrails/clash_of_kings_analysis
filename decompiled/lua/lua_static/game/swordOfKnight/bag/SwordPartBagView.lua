--[[
Description: 骑士之剑背包
Author: HanXiaoQiang
Date: 2020-08-12 16:04:30
LastEditTime: 2020-09-15 10:26:42
LastEditors: HanXiaoQiang
--]]
local SwordPartBagView = class("SwordPartBagView",PopupBaseView)
local CONST_DATA = Drequire("game.swordOfKnight.models.SwordOfKnightConstData")

function SwordPartBagView:create()
    local view = SwordPartBagView.new()
    Drequire("game.swordOfKnight.bag.SwordPartBagView_ui"):create(view, 0)
	view:initView()
  	return view
end

function SwordPartBagView:initView(  )
	self.m_touchedCellIndex = -1
	self.m_touchedItemIndex = -1
    self.m_curList = {}
    self.m_data = {}
    self.ui.m_selectNode1:setVisible(false)    
    self.SELECT_TYPE = {} --筛选,前4位是部件,后6位是品质
    self.SELECT_TYPE[1] = 1 --默认展示第一个部件
    self.ui.m_btnPart1:setEnabled(false)
    self.select_offset = 5 --品质0-5对齐字段
    for i=2,10 do        
        self.SELECT_TYPE[i] = i >= self.select_offset and 1 or 0 --品质默认是全选的
    end
end

function SwordPartBagView:refreshView()
	self.m_curList = {}    
    self.m_cacheToolInfo = self.m_cacheToolInfo or {} --缓存道具品质/部件信息
    local dataList = ToolController:call("getInstance"):getProperty("m_allTools")
    table.sort(dataList,function ( a,b )
    	return tonumber(a) < tonumber(b)
    end)
    for i=1, #dataList do
        local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(dataList[i]))
        if tinfo then
            --TODO 筛选出制定道具
            if tinfo:call("getCNT") > 0 and tinfo:getProperty("type") == 65 then
                if not self.m_cacheToolInfo[tostring(dataList[i])] then
                    --@TEST 部件根据配置取值
                    self.m_cacheToolInfo[tostring(dataList[i])] = {color = tinfo:getProperty("color"), part = (i%4)+1}
                end
	        	self.m_curList[#self.m_curList+1] = dataList[i]
	        end
	    end
    end
    self:refreshTabView()
end

function SwordPartBagView:refreshTabView()
    --获取筛选后的数据
    local function getSelectData()
        local ret = {}
        for k, id in ipairs(self.m_curList) do
            local _color,_part
            _color = self.m_cacheToolInfo[tostring(id)].color
            _part = self.m_cacheToolInfo[tostring(id)].part
            if self.SELECT_TYPE[self.select_offset + _color] == 1 and self.SELECT_TYPE[_part] == 1 then
                print("hxq color is:",_color," part is:",_part)
                table.insert(ret,id)
            end
        end
        return ret
    end
    local selectData = getSelectData()
    self.m_data = {}
    self.m_touchedCellIndex = -1
    self.m_touchedItemIndex = -1
    local str = ""    
    for i=1,#selectData do        
        if (i%4~=0) and i~=#selectData then 
            str = str .. selectData[i] .. "|"
        else
            str = str .. selectData[i]
            local listObj = {}
            listObj.itemIdStr = str
            listObj.touchedCellIndex = self.m_touchedCellIndex
            listObj.touchedItemIndex = self.m_touchedItemIndex
            self.m_data[#self.m_data+1] = listObj
            str = ""
        end
    end
    self.ui:setTableViewDataSource("m_itemList", self.m_data)
end

function SwordPartBagView:cellSizeForTable(tab, idx)
	if idx == self.m_touchedCellIndex then
		return 640,350
	else
	    return 640,120
	end
end

function SwordPartBagView:getCellTouchedBack( dict )
	local tbl = dictToLuaTable(dict)
	if tbl.touchedCellIndex then
		local oldTouchedCellIndex = self.m_touchedCellIndex
		local oldTouchedItemIndex = self.m_touchedItemIndex
		if oldTouchedItemIndex == tonumber(tbl.touchedItemIndex) and oldTouchedCellIndex == tonumber(tbl.touchedCellIndex) then 
			self.m_touchedCellIndex = -1
			self.m_touchedItemIndex = -1 
		else
			self.m_touchedCellIndex = tonumber(tbl.touchedCellIndex)
			self.m_touchedItemIndex = tonumber(tbl.touchedItemIndex)
		end
		for k,v in pairs(self.m_data) do
			v.touchedCellIndex = self.m_touchedCellIndex
			v.touchedItemIndex = self.m_touchedItemIndex
		end
		local offset = self.ui.m_itemList:getContentOffset()
		if oldTouchedCellIndex == -1 then
		    if self.m_touchedCellIndex ~= -1 then
		        offset.y = offset.y - 230
		    else
		        offset.y = offset.y + 230
		    end
		else
			if self.m_touchedCellIndex == -1 then
		        offset.y = offset.y + 230
		    end
		end

		self.ui:setTableViewDataSource("m_itemList", self.m_data)
		self.ui.m_itemList:setContentOffset(offset)
	end
end

function SwordPartBagView:onEnter()
	self:setTitleName(getLang("176519"))
	self:call("showCloseBtn", true)
	gNotifierCenter:listen(CONST_DATA.NOTIFI.Bag_Cell_Touched, self.getCellTouchedBack, self)
	gNotifierCenter:listen(CONST_DATA.NOTIFI.Bag_View_Refresh, self.refreshView, self)
	--刷新数量
	self:refreshView()
end

function SwordPartBagView:onExit(  )
	self:call("showCloseBtn", false)
	gNotifierCenter:ignoreScope(self)
end

--部件筛选
function SwordPartBagView:onClickPart(index)
    for i=1,4 do
        self.SELECT_TYPE[i] = i == index and 1 or 0
        self.ui["m_btnPart"..i]:setEnabled(i~= index)
    end
    self:refreshTabView()
end

function SwordPartBagView:onClickPart1()
    self:onClickPart(1)
end

function SwordPartBagView:onClickPart2()
    self:onClickPart(2)
end

function SwordPartBagView:onClickPart3()
	self:onClickPart(3)
end

function SwordPartBagView:onClickPart4()
	self:onClickPart(4)
end

function SwordPartBagView:onSelectBtnClick()
	self.ui.m_selectNode1:setVisible(not self.ui.m_selectNode1:isVisible())
end

--品质筛选
function SwordPartBagView:onRButtonClick(index)
    --全选/全不选
    if index == 7 then
        local hasSelect = self.ui.m_allSelectSprite:isVisible()
        self.ui.m_allSelectSprite:setVisible(not hasSelect)
        local ui_index = 1
        for i=self.select_offset,10 do
            self.ui["m_rSelectSprite"..ui_index]:setVisible(not hasSelect)
            self.SELECT_TYPE[i] = hasSelect and 0 or 1
            ui_index = ui_index + 1
        end
    --单选
    else        
        local hasSelect = self.ui["m_rSelectSprite"..index]:isVisible()
        self.ui["m_rSelectSprite"..index]:setVisible(not hasSelect)
        self.SELECT_TYPE[self.select_offset+index-1] = hasSelect and 0 or 1
    end
end

function SwordPartBagView:onRButton1Click()
	self:onRButtonClick(1)
end

function SwordPartBagView:onRButton2Click()
	self:onRButtonClick(2)
end

function SwordPartBagView:onRButton3Click()
	self:onRButtonClick(3)
end

function SwordPartBagView:onRButton4Click()
	self:onRButtonClick(4)
end

function SwordPartBagView:onRButton5Click()
	self:onRButtonClick(5)
end

function SwordPartBagView:onRButton6Click()
	self:onRButtonClick(6)
end

function SwordPartBagView:onAllButtonClick()
	self:onRButtonClick(7)
end

function SwordPartBagView:onYesButtonClick()
    self:refreshTabView()
    self.ui.m_selectNode1:setVisible(false)
end

return SwordPartBagView
