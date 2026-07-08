---------------------------------------------------------------------------------------------
-- 模块 : COK - 装扮
-- 描述 : 附魔展示视图
---------------------------------------------------------------------------------------------
local FuMoNewView = class("FuMoNewView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local FuMoBuffInfoCell = Drequire('game.FuMo.FuMoBuffInfoCell')
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function FuMoNewView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "FuMo_face")
    utils.getExtendClass( "Template_ui" ):create(self,"FuMoNewView.ccbi",0,nil,true,{
        'onHelpBtnClick','onFuMoOneKey','onFuMoButtonClick', 'onTipsButtonClick', 'onAddButtonClick'
    })
	self:initView()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function FuMoNewView:initView()
    self.mgrIns = FuMoNewMgr.getInstance()
    self.m_commond = self.mgrIns:getFuMoNewCommod()
    self.m_query = self.mgrIns:getFuMoNewQuery()
    self.m_itemId = self.m_query:getCostItem()
    gNotifierCenter:listen(Events.OnSkinEnchantNewBack, self.refreshView, self)
    gNotifierCenter:listen(Events.OnSkinOneKeyEnchantNewBack, self.refreshView, self)
	local iconPic = CCLoadSprite:call("createSprite", "icon_fumo_zibaoshi.png") --213782
	if iconPic then
		iconPic:setScale(0.5)
        self.ui.m_nodeItem:addChild(iconPic)
	end
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_fumoBtn, getLang("9200684"))	    --9200684=附魔
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_fumoOneKeyBtn, getLang("9200720"))	--9200720=一键附魔
    if self.m_query:checkShowFumoOne() then
        self.ui.m_fumoOneKeyBtn:setPositionX(-150)
        self.ui.m_fumoBtn:setVisible(true)
    end
    self:initTableView()
    self:refreshView()
    return true
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function FuMoNewView:onEnter()
    self.ui.m_desLbl:setString(getLang('9200294'))
    self.ui.m_titleTxt:setString(getLang('9200684'))
    UIComponent:call("showPopupView", 1)
end
---------------------------------------------------------------------------------------------
-- onHelpBtnClick -- 进入帮助说明
---------------------------------------------------------------------------------------------
function FuMoNewView:onHelpBtnClick()
	local params = {}
    params.title = getLang("102271")
    params.info = getLang("9200694")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function FuMoNewView:refreshView()
    local needCnt = self.m_query:getCurExp()
    local curLevel = self.m_query:getCurLevel()
    self.ui.m_nextNode:removeAllChildren()
    self.ui.m_nextNode:setPositionY(-270)
    if needCnt == -1 then
        self.ui.m_maxLv:setString(getLang('9200287')) --9200287=已达最大值
        self.ui.m_fumoBtn:setEnabled(false)
        self.ui.m_fumoOneKeyBtn:setEnabled(false)
        self.ui.m_itemNumLabel1:setString('')
        self.ui.m_itemNumLabel2:setString('')
        self.ui.m_itemNumLabel3:setString("") 
    else
        local curNum = utils.getItemNum(self.m_itemId)
        self.ui.m_itemNumLabel1:setString(CC_ITOA_2K(curNum)) --我的魔晶
        self.ui.m_itemNumLabel2:setString(CC_CMDITOA(needCnt)) --需要魔晶
        self.ui.m_itemNumLabel3:setString("/") 
        self.ui.m_fumoBtn:setEnabled(curNum>=needCnt)
        self.ui.m_fumoOneKeyBtn:setEnabled(curNum>=needCnt)

        local nextBuff = self.m_query:getNextBuff(tostring(curLevel))
		local list = string.split(nextBuff.skill_dialog, '|')
        local height = 0
		if list then
			for i=1,#list do
				local title = nil
				if i == 1 then
					title = getLang('9200277') -- 9200277=下档加成：
				end
				local content = nil
				local config = string.split(list[i], ';')
				if config and #config>=2 then
					content = getLang(config[1], config[2])
				end
		    	local cell = FuMoBuffInfoCell:create(title, content, cc.c3b(46,128,146))
                cell.ui.m_title:setColor(cc.c3b(181,181,181))
		    	self.ui.m_nextNode:addChild(cell)
		    	height = height + 30
		    	cell:setPosition(cc.p(0, 0 - height))
			end
		end
        self.ui.m_nextNode:setPositionY(-270 + height)
    end
    self.ui.m_curLv:setString(curLevel)
    local bufDialogList = self.m_query:getBufDialogList(curLevel)
    self:setTableViewDataSource('m_listView', bufDialogList)
    self.m_curLevel = curLevel
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function FuMoNewView:initTableView()
    TableViewSmoker:createView(self.ui, "m_listView", 
    "game.FuMo.FuMoNew.View.FuMoNewCell", 1, 5, "FuMoNewCell")
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function FuMoNewView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end
---------------------------------------------------------------------------------------------
-- onFuMoButtonClick -- 点击附魔
---------------------------------------------------------------------------------------------
function FuMoNewView:onFuMoButtonClick(pSender, event)
    if utils.delayClickBtn(pSender, 0.5) then
        return
    end
    self.m_commond:reqSkinEnchantNew()
end
---------------------------------------------------------------------------------------------
-- onFuMoOneKey -- 点击一键附魔
---------------------------------------------------------------------------------------------
function FuMoNewView:onFuMoOneKey(pSender, event)
    if utils.delayClickBtn(pSender, 0.5) then
        return
    end
    self.m_commond:reqSkinOneKeyEnchantNew()
end
---------------------------------------------------------------------------------------------
-- onTipsButtonClick -- 点击预览
---------------------------------------------------------------------------------------------
function FuMoNewView:onTipsButtonClick()
    local bufList = self.m_query:getBufList()
	if bufList then 
		local currentLv = tostring(self.m_curLevel)
        local param = {}
		for k,v in pairs(bufList) do 
            table.insert(param, {
                isCurLevel = v.level == currentLv,
                skill_dialog = v.skill_dialog,
                add_pic = v.add_pic,
                level = v.level,
            })
		end
		local view = Drequire("game.FuMo.FuMoBuffRewardView"):create(param)
		if view then
    		PopupViewController:addPopupView(view)
    	end
    end
end
---------------------------------------------------------------------------------------------
-- onAddButtonClick -- 点击获取
---------------------------------------------------------------------------------------------
function FuMoNewView:onAddButtonClick(  )
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create("213782"))
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function FuMoNewView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
return FuMoNewView
