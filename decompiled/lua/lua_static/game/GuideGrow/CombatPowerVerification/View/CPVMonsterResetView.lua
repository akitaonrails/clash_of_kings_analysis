
---------------------------------------------------------------------------------------------
-- 模块 : COK - 战力验证 
-- 描述 : 战力验证 怪物切换视图
---------------------------------------------------------------------------------------------
local CPVMonsterResetView = class("CPVMonsterResetView", PopupBaseView)
local LVELE_CNT = 5
local ARMY_TYPES = 4
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"CPVMonsterResetView.ccbi",0,nil,true,{
        'onClickConfirm', 'onBtnShowSelect1', 'onBtnShowSelect2'
    })
	self:initView()
    self:registerTouchFuncs()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:initView()
    LuaScriptGuideController:getInstance():addUI("CPVMain_SEL_1", self.ui.m_btnSelect1)
    LuaScriptGuideController:getInstance():addUI("CPVMain_SEL_2", self.ui.m_btnSelect2)
    LuaScriptGuideController:getInstance():addUI("CPVMain_SEL_3", self.ui.m_btnConfirm)
    self.mgrIns = CombatPowerVerificationMgr.getInstance()
    self.command = self.mgrIns:getCommand()
    self.query = self.mgrIns:getQuery()
    gNotifierCenter:listen(Events.OnCPVSelectMonster, self.refreshView, self)
    self.ui.m_select1:setVisible(false)
    self.ui.m_select2:setVisible(false)
    self.command:setSelectLevel(self.query:getMonsterCurLevel())
    self.command:setSelectType(self.query:getMonsterCurType())
    self:initStaticTxt()
    self:initSelectNodes()
    self:refreshView()
    return true
end
---------------------------------------------------------------------------------------------
-- initStaticTxt -- 初始化静态文本
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_titleTxt, getLang('52660335')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
        {self.ui.m_btnConfirm, getLang('confirm')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end
---------------------------------------------------------------------------------------------
-- initSelectNodes -- 初始化选项
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:initSelectNodes()
    local levelNodeTbl = {}
    for i = 1, LVELE_CNT do
        local node = Drequire('game.GuideGrow.CombatPowerVerification.View.CPVMonsterSelectNode'):create()
        local params = {
            parentNode = self.ui.m_select1
        }
        node:refreshNode(1, i, params)
        node:setPosition(ccp(0, 23 - 48 * i))
        self.ui.m_selectRoot1:addChild(node)
        table.insert(levelNodeTbl, node)
    end
    self.m_levelNodeTbl = levelNodeTbl
    local typeNodeTbl = {}
    for i = 1, ARMY_TYPES do
        local node = Drequire('game.GuideGrow.CombatPowerVerification.View.CPVMonsterSelectNode'):create()
        local params = {
            parentNode = self.ui.m_select2
        }
        node:refreshNode(2, i, params)
        node:setPosition(ccp(0, 23 - 48 * i))
        self.ui.m_selectRoot2:addChild(node)
        table.insert(typeNodeTbl, node)
    end
    self.m_typeNodeTbl = typeNodeTbl
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:refreshView()
    local monsterData = self.query:getSelectMonster()
    if not monsterData then
        return
    end
    local config_id = monsterData.model
    self.ui.m_monsterPos:removeAllChildren()
    local monster_node = Drequire('game.GuideGrow.CombatPowerVerification.View.CPVMonsterNode'):create(config_id)
    self.ui.m_monsterPos:addChild(monster_node)
    self.ui.m_monsterName:setString(getLang(monsterData.name))

    self.ui.m_powerNode:removeAllChildren()
    local powerTxt = string.join('', '<s 22><c 12c326FF>', monsterData.power)
    local txt = string.join("", "<s 22><c FF9141FF>", getLang('52660312', powerTxt))
    local contentLabel = IFHyperlinkText:call("create",txt,cc.size(500,0), true, false)
    self.ui.m_powerNode:addChild(contentLabel)

    local selectLevel = self.query:getSelectLevel()
    self.ui.m_selectLevel:setString(self.query:getSelectLevelDes(selectLevel))
    local selectType = self.query:getSelectType()
    self.ui.m_selectType:setString(self.query:getSelectTypeDes(selectType))
    self.ui.m_select1:setVisible(false)
    self.ui.m_select2:setVisible(false)
    self.ui.m_levelSpr:setFlipY(self.ui.m_select1:isVisible())
    self.ui.m_typeSpr:setFlipY(self.ui.m_select2:isVisible())
end
---------------------------------------------------------------------------------------------
-- onTouchBegan -- 触摸开始
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end
---------------------------------------------------------------------------------------------
-- onTouchMoved -- 触摸移动
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:onTouchMoved(x, y)
end
---------------------------------------------------------------------------------------------
-- onTouchEnded -- 触摸结束
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end
---------------------------------------------------------------------------------------------
-- onClickConfirm -- 点击确认
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:onClickConfirm()
    self.command:setMonsterCurLevel(self.query:getSelectLevel())
    self.command:setMonsterCurType(self.query:getSelectType())
    gNotifierCenter:trigger(Events.OnCPVSelectMonsterConfirm)
    self:closeSelf()
end
---------------------------------------------------------------------------------------------
-- onBtnShowSelect1 -- 点击展示难度选项
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:onBtnShowSelect1()
    if self.ui.m_select2:isVisible() then
        return
    end
    self.ui.m_select1:setVisible(not self.ui.m_select1:isVisible())
    self.ui.m_levelSpr:setFlipY(self.ui.m_select1:isVisible())
    for _, node in ipairs(self.m_levelNodeTbl) do
        node:refreshSelect()
    end
end
---------------------------------------------------------------------------------------------
-- onBtnShowSelect2 -- 点击展示兵种
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:onBtnShowSelect2()
    if self.ui.m_select1:isVisible() then
        return
    end
    self.ui.m_select2:setVisible(not self.ui.m_select2:isVisible())
    self.ui.m_typeSpr:setFlipY(self.ui.m_select2:isVisible())
    for _, node in ipairs(self.m_typeNodeTbl) do
        node:refreshSelect()
    end
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function CPVMonsterResetView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
return CPVMonsterResetView