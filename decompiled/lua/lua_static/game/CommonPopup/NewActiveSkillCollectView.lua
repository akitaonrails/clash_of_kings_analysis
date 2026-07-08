-- @Author:fenghaibin 
-- @Date: 2022-06-15
-- @Description: 收藏技能分页选择页面

-- 后端定的：“page”（“100”，代表第一页收藏）。左起的三位二进制，，
local PAGE_NUM = 3
NewActiveSkillController = NewActiveSkillController or {}
local NewActiveSkillCollectView = class("NewActiveSkillCollectView", PopupBaseView)
function NewActiveSkillCollectView:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"NewActiveSkillCollectView.ccbi",0,nil,true,
    {'onClickCancelBtn','onClickConfirmBtn','onClickPage1','onClickPage2','onClickPage3'})
    self:registerTouchFuncs()
	self:initView(params)
end

function NewActiveSkillCollectView:initView(params)
    self.m_data = params
    self:initStaticTxt()
    local collectPageTbl = NewActiveSkillController:getCollectPageData(params.skill_id)
    for i=1,PAGE_NUM do
        self.ui['m_checkBox'..i]:setVisible(collectPageTbl[i] == '1')
    end
    self.m_collectPageTbl = collectPageTbl
end

function NewActiveSkillCollectView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_titleTxt, getLang('52045662')},
        {self.ui.m_des1, getLang('52045663')},
        {self.ui.m_des2, getLang('52045664')},
        {self.ui.m_des3, getLang('52045665')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
    local buttonTextArr = {
        {self.ui.m_confirmBtn, getLang('confirm')},
        {self.ui.m_cancelBtn, getLang('cancel_btn_label')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function NewActiveSkillCollectView:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_touchBg,x,y) then
		return true
	end
	return false
end

function NewActiveSkillCollectView:onTouchMoved(x, y)
end

function NewActiveSkillCollectView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_touchBg,x,y) then
        self:closeSelf()
	end
end

function NewActiveSkillCollectView:onClickCancelBtn()
    self:closeSelf()
end

function NewActiveSkillCollectView:closeSelf()
	PopupViewController:call("removePopupView", self)
end

function NewActiveSkillCollectView:onClickConfirmBtn()
    local allPageState = ''
    for _,v in ipairs(self.m_collectPageTbl) do
        allPageState = allPageState .. v
    end
    -- cclog(allPageState)
    NewActiveSkillController:reqChangeCollectState(self.m_data.page, self.m_data.skill_id, allPageState)
    self:closeSelf()
end

function NewActiveSkillCollectView:onClickPage1()
    self:resetPageState(1)
end

function NewActiveSkillCollectView:onClickPage2()
    self:resetPageState(2)
end

function NewActiveSkillCollectView:onClickPage3()
    self:resetPageState(3)
end

function NewActiveSkillCollectView:resetPageState(pageIdx)
    local curPageState = self.m_collectPageTbl[pageIdx]
    self.m_collectPageTbl[pageIdx] = curPageState == '1' and '0' or '1'
    self.ui['m_checkBox'..pageIdx]:setVisible(self.m_collectPageTbl[pageIdx]=='1')
end

return NewActiveSkillCollectView