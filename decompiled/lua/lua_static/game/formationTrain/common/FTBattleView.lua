-- @Author: haoyanwei
-- @Date:   2020-02-17 15:45:01
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-03-13 17:02:03
--出征是的阵法选择界面
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTBattleView = class('FTBattleView', function ( )
    return PopupBaseView:create()
end)

function FTBattleView:create(dict)
    local view = FTBattleView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
    Drequire("game.formationTrain.common.FTBattleView_ui"):create(view)
    if view:initView(dict) then
        return view
    end
end

function FTBattleView:initView( dict )
	self:registerTouchFuncs()
	self.openType = 0 -- 0:出征选择界面  1:编队MarchFormationView 2死斗 3忽略出征防守状态
	local dictData = dictToLuaTable(dict)
	if dictData.type ~= nil then
        if dictData.type == "MarchFormation" then
            self.openType = 1
        elseif dictData.type == "MarchDead" then    --领主死斗
			self.openType = 2
		elseif dictData.type == "Knight" then
			self.openType = 3
        end
	end
	self.m_excludeIds = dictData.excludeIds or {}
    self.m_type = tonumber(dictData.type) or 0 --1/选择守护阵法界面 0/出征选择
    self.selectID = tonumber(dictData.aormationId) or -1
    self.control = FormationTrainCtr:getInstance()
    self.bagModel = self.control:getBagModel()
   	self.selectList = self.bagModel:getBattleItems({type = self.m_type, openType = self.openType, excludeIds = self.m_excludeIds})
   	local obj = self:getPageDataByPage(self.selectID)
   	if obj then
   		obj.select = true
   	else
   		self.selectID = -1
   	end
   	self.ftPages = self.bagModel:getFTPages()

	self.ui.m_titleLabel:setString(getLang("9700220"))
    self.ui.m_propTip:setString(getLang("9700219"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("105260"))

    self.ui:setTableViewDataSource("m_selectTbl",self.selectList)
	self:refreshPros()

	return true
end

function FTBattleView:getPageDataByPage( page )
	-- 根据阵法页获取阵法信息
	if page == -1 then
		return null
	end
	local idx1 = math.floor((page-1)/4)+1
	local idx2 = (page-1)%4+1
	if self.selectList[idx1] and self.selectList[idx1][idx2] then
		return self.selectList[idx1][idx2]
	end
end

function FTBattleView:getPagePros( page )
	-- 获取阵法页的属性
	if not self._pageTems then
		self._pageTems = {}
	end
	local data = self._pageTems[page]
	if not data  then
		data = self.bagModel:getPageEffects(self.ftPages[page] or {})
		self._pageTems[page] = data
	end
	return data
end

function FTBattleView:refreshPros(  )
	-- 刷新属性
	if self.selectID == -1 then
		self.ui.m_propTbl:setVisible(false)
		self.ui.m_propTip:setVisible(true)
	else
		self.ui.m_propTbl:setVisible(true)
		self.ui.m_propTip:setVisible(false)
		local prosList = self:getPagePros(self.selectID)
		self.ui:setTableViewDataSource("m_propTbl",prosList)
	end
end

function FTBattleView:onTouchBegan( x,y )
    self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
    end
    return true
end

function FTBattleView:onTouchMoved(x,y)
    
end

function FTBattleView:onTouchEnded( x,y )
    if not isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType ~= 1 then
        self:call("closeSelf")
    end
end

function FTBattleView:onClickBack(  )
	self:call("closeSelf")
end

function FTBattleView:onClickConfirm( ... )
	self:onClickBack()
end

function FTBattleView:onSelectItem( page )
	-- 选中阵法
	if page == self.selectID then
		local obj = self:getPageDataByPage(page)
	   	if obj then
	   		obj.select = not obj.select
	   	end
	   	self.selectID = -1
	else
		local obj = self:getPageDataByPage(self.selectID)
	   	if obj then
	   		obj.select = false
	   	end
	   	obj = self:getPageDataByPage(page)
	   	if obj then
	   		obj.select = true
	   	end
	   	self.selectID = page
	end
	self.ui:setTableViewDataSource("m_selectTbl",self.selectList)

	self:refreshPros()
end

function FTBattleView:onEnter( ... )
	-- body
	gNotifierCenter:listen(Events.FTBattleItemSelect, self.onSelectItem, self)
end

function FTBattleView:onExit( ... )
	-- body
	gNotifierCenter:ignore(Events.FTBattleItemSelect, self.onSelectItem, self)
	if self.selectID == -1 then
		self.selectID = ''
	else
		self.selectID = tostring(self.selectID)
	end
	CCSafeNotificationCenter:postNotification("msg_battleview_aormation",CCString:create(self.selectID))
end

return FTBattleView