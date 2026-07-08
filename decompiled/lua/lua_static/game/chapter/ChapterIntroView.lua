--[[ 
	章节介绍界面
	2019.3.5	Awen
 ]]
local ChapterIntroView = class("ChapterIntroView", function() 
	return PopupBaseView:create() 
end)
ChapterIntroView.__index = ChapterIntroView
--[[ 
	data{
		para: '',
	}
 ]]
function ChapterIntroView.create(data)
	local view = ChapterIntroView.new()
	require("game.chapter.ChapterIntroView_ui"):create(view, 1)
	if view:initView(data) == true then
		return view
	end
end

function ChapterIntroView:initView(data)
	Dprint("ChapterIntroView:initView", data:valueForKey("para"):getCString())
	
	if data == nil then
		Dprint('ChapterIntroView:initView [data is nil]')
		return false
	end
	
	--初始设置 
	self.ui.m_sprBg:setScale(3)
	self.ui.m_sprBg:setOpacity(0)
	self.ui.m_sprIcon:setOpacity(0)
	self.ui.m_labelTitle:setOpacity(0)
	self.ui.m_labelText:setOpacity(0)

	local _text = data:valueForKey("para"):getCString()
	local _textTbl = string.split(_text, "|")
	if #_textTbl == 2 then
		self.ui.m_labelTitle:setString(getLang(_textTbl[1]))
		self.ui.m_labelText:setString(getLang(_textTbl[2]))
	else
		self.ui.m_labelText:setString(getLang(_textTbl[1]))
	end
	

	return true
end

function ChapterIntroView:onEnter()
	Dprint("ChapterIntroView:onEnter")
	-- 背景动画
	local _bgSpawn1 = cc.Spawn:create( cc.FadeIn:create(1),  cc.ScaleTo:create(0.5, 2) )
	local _bgDelay = cc.DelayTime:create(2)
	local _bgSpawn2 = cc.Spawn:create( cc.FadeOut:create(0.7), cc.ScaleTo:create(0.7, 3) )
	local function callback()
		PopupViewController:call("removePopupView", self)
	end
	local _bgFun = cc.CallFunc:create(callback)
	local _bgSeq = cc.Sequence:create(_bgSpawn1, _bgDelay, _bgSpawn2, _bgFun)
	self.ui.m_sprBg:runAction(_bgSeq)

	-- 图标动画
	local _iconSeq = cc.Sequence:create(
		cc.DelayTime:create(0.5),
		cc.FadeIn:create(1),
		cc.DelayTime:create(2),
		cc.FadeOut:create(0.7)
	)
	self.ui.m_sprIcon:runAction(_iconSeq)

	-- 标题动画
	local _titleSeq = cc.Sequence:create(
		cc.DelayTime:create(0.5),
		cc.FadeIn:create(1),
		cc.DelayTime:create(2.5),
		cc.FadeOut:create(0.7)
	)
	self.ui.m_labelTitle:runAction(_titleSeq)
	
	-- 描述动画
	local _textSeq = cc.Sequence:create(
		cc.DelayTime:create(0.5),
		cc.FadeIn:create(1),
		cc.DelayTime:create(2.5),
		cc.FadeOut:create(0.7)
	)
	self.ui.m_labelText:runAction(_textSeq)
end

return ChapterIntroView