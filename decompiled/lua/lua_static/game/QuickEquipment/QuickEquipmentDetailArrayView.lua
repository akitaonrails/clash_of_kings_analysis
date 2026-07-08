local QuickEquipmentDetailArrayView = class("QuickEquipmentDetailArrayView", function()
    return cc.Layer:create()
end)

function QuickEquipmentDetailArrayView:create(param)
    MyPrint("QuickEquipmentDetailArrayView:create++++++++++")
	local view = QuickEquipmentDetailArrayView.new()
	Drequire("game.QuickEquipment.QuickEquipmentDetailArrayView_ui"):create(view)
	if view:initView(param) then
		return view
	end
end

function QuickEquipmentDetailArrayView:initView(param)
    self.viewSize = param.viewSize
    self.parent = param.heroInfo
    self.saveBtn = param.saveBtn

    -- self:setContentSize(self.viewSize)
    self:setScale(self.viewSize.width/self:getContentSize().width)
    self:setPositionY(self.viewSize.height)

    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)   
    self.openType = 0 -- 0:出征选择界面  1:编队MarchFormationView
    local dictData = dictToLuaTable(dict)
    self.selectID = dictData.aormationId
    if dictData.type ~= nil and dictData.type == "MarchFormation" then
        self.openType = 1
    end
    self.m_type = tonumber(dictData.type) or 0 --1/选择守护阵法界面 0/出征选择
    self.ctl = TacticalDepController.getInstance()
    --如果是从阵法界面进入，减少不必要的请求
    if self.m_type == 0 then
        self.ctl:reqData()
    else
        self:refreshView()
    end
    CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
    local cellSizeForTable = function(tab, idx)
		return self:setCellSize(tab, idx)
    end
    self.ui.m_propTbl:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    --test
    self.ui.m_propTip:setString(getLang("9700219"))
    -- self:setPropInfo()
    -- self:setSelectTbl()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("105260"))
    return true
end

function QuickEquipmentDetailArrayView:onTouchBegan( x,y )
    self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end
    return true
end

function QuickEquipmentDetailArrayView:onTouchMoved(x,y)
    
end

function QuickEquipmentDetailArrayView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
        self:call("closeSelf")
    end
end

function QuickEquipmentDetailArrayView:refreshView()
    self:setPropInfo()
    self:setSelectTbl()
end

--阵法属性信息
function QuickEquipmentDetailArrayView:setPropInfo()
    if self.selectID ~= "" then
        local name = self.ctl.TacticalActData[self.selectID].name
        self.ui.m_propTitle:setString(getLang(name))      
        self.ui.m_propTbl:setVisible(true)
        self.ui.m_propTip:setVisible(false)
        local data = self.ctl.TacticalActData[self.selectID].propInfo or {}
        local propData = {}
        for type,item in pairs(data) do
            local key = self.selectID.."_"..tostring(type).."_"..tostring(item.level)
            local prop_data = self.ctl.TacticalPropInfo[key]
            local eff_names =  string.split(prop_data.effect_name,"|")
            local eff_values = string.split(prop_data.effect_value,"|")
            local descTbl = string.split(prop_data.description,"|")
            -- local eff_color = prop_data.color
            local subProps = {}
            --验证一下
            if #eff_names == #eff_values then
                for i=1,#eff_names do
                    propData[#propData+1] = {data=prop_data,desc = descTbl[i],effect_name = eff_names[i],effect_value = eff_values[i],type=2}
                end
            else
                dump("error!! TacticalDepUnLockView:setPropInfo,CHECK XML TABLE")
            end  
        end
        self.ui:setTableViewDataSource("m_propTbl",propData)
    else
        self.ui.m_propTip:setVisible(true)
        self.ui.m_propTbl:setVisible(false)
    end
end

--设置可选择阵法
function QuickEquipmentDetailArrayView:setSelectTbl( )
    local TacActData = {}
    for k,v in pairs(self.ctl.TacticalActData or {}) do
        table.insert( TacActData, v )
    end

    table.sort( TacActData, function(a,b)
        return tonumber(a.index) < tonumber(b.index)
    end )
    self.selectTbl = {}    
    for index = 1,#TacActData,4 do
        local tempTbl = {}
        for j=index,index + 3 do
            if j <= #TacActData then
                table.insert(tempTbl,TacActData[j])
            end
        end
        table.insert(self.selectTbl, {data = tempTbl,parent = self})
    end
    self.ui:setTableViewDataSource("m_selectTbl",self.selectTbl)
end

function QuickEquipmentDetailArrayView:onShow()
end

function QuickEquipmentDetailArrayView:checkChanged()
end

function QuickEquipmentDetailArrayView:saveData()
end

function QuickEquipmentDetailArrayView:reset()
end

return QuickEquipmentDetailArrayView