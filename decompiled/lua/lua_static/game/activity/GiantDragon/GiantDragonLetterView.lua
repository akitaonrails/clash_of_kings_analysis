-- @Author:fenghaibin 
-- @Date: 2021-11-18
-- @Description: 巨龙活跃活动 信件主页面

local GiantDragonLetterView = class("GiantDragonLetterView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")

local CELL_SIZE = 250
local MOVE_TIME = 1
function GiantDragonLetterView:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "GiantDragon_cartoon_face")
    utils.getExtendClass( "Template_ui" ):create(self,"GiantDragonLetterView.ccbi",0,nil,true,
    {"onClickClose", "onCancelClick", "onOkClick", "onShareClick", "onBtnPage1", "onBtnPage2", "onBtnPage3"})
	self:initView()
end

function GiantDragonLetterView:initView()
    self:registerTouchFuncs()
    self:initStaticTxt()
    self:getMgrIns():getEvent('onMarkBack'):add(self.onMarkBack,self)
    self.shareId = self:getMgrIns():getShareId()
    self.ui.m_shareNode:setVisible(not string.isNilOrEmpty(self.shareId)) 

    local strValue = getLang("52246982")
    local tcolor = cc.c3b(85,62,31)
    local goldEnvelop = self:getMgrIns():getCurDataMem("goldEnvelop")
    if goldEnvelop == '1' then
        strValue = getLang("52246983")
        tcolor = cc.c3b(250, 200, 94)
        self:resetSprite(self.ui.m_letterBg2, "GiantDragon_letterH2.png")
        self:resetSprite(self.ui.m_letterBg1, "GiantDragon_letterH1.png")
        self:resetSprite(self.ui.m_downPage1, "GiantDragon_letterH4.png")
        self:resetSprite(self.ui.m_midPage1, "GiantDragon_letterH3.png")
        self.ui.m_time1:setColor(tcolor)
        self.ui.m_actName1:setColor(tcolor)
        self.ui.m_actName1:setPositionY(210)
        self.ui.m_actDes1:setColor(tcolor)
        self.ui.m_actDes1:setPositionY(160)
        self.ui.m_titlePage3:setColor(tcolor)
        self.ui.m_contentPage3:setColor(tcolor)
        self.ui.m_titlePage4:setColor(tcolor)
        self.ui.m_okBtnTxt:setString(getLang('52246985'))
    end

    local ts = cc.size(350,360)
    local resLabel = utils.getExtendClass("adaptLabelTTF").create(strValue,ts,{tcolor,16})
    self.ui.m_contentNodePage4:addChild(resLabel)

    local dialogLabel = utils.getExtendClass("adaptLabelTTF").create(getLang('52247039'),cc.size(120,50),{cc.c3b(0, 0, 0),12})
    self.ui.m_conten4Page2Node:removeAllChildren()
    self.ui.m_conten4Page2Node:addChild(dialogLabel)

    self:initAnimAndParNode( )
    self:refreshShowPage(1)
    self.ui.m_parNode:setVisible(true)
    self.ui.m_letterBg2:setVisible(true)
end

function GiantDragonLetterView:refreshShowPage( curPageIdx )
    self.m_curPageIdx = curPageIdx
    self.ui.m_page1:setVisible(curPageIdx == 1)
    self.ui.m_page2:setVisible(curPageIdx == 2)
    self.ui.m_page3:setVisible(curPageIdx == 3)
    self.ui.m_page4:setVisible(curPageIdx == 4)

    local btnName = 'm_btnPage' .. curPageIdx 
    if curPageIdx == 4 then
        btnName = 'm_okBtn'
    end
    local pos_x, pos_y = self.ui[btnName]:getPosition()
    self.ui.m_parNode:setPosition(ccp(pos_x, pos_y))
end

function GiantDragonLetterView:resetSprite( spr, sprName )
    local picFrame = utils.getSafeSpriteFrame( sprName, "blankFrame.png" )
    if picFrame then
        spr:setSpriteFrame(picFrame)
    end
end

function GiantDragonLetterView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_time1, '52246973'},
        {self.ui.m_actName1, '52246974'},
        {self.ui.m_actDes1, '52246975'},
        {self.ui.m_conten1Page2, '52247036'},
        {self.ui.m_conten2Page2, '52247037'},
        {self.ui.m_conten3Page2, '52247038'},
        {self.ui.m_conten4Page2, '52247039'},
        {self.ui.m_titlePage3, '52246976'},
        {self.ui.m_contentPage3, '52246977'},
        {self.ui.m_down1Page3, '52246979'},
        {self.ui.m_down2Page3, '52246980'},
        {self.ui.m_down3Page3, '52246980'},
        {self.ui.m_titlePage4, '52246981'},
        {self.ui.m_okBtnTxt, '52246984'},
        {self.ui.m_cancelBtnTxt, '52246986'},
        {self.ui.m_shareBtnTxt, '52246987'},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(getLang(v[2]))
	end
end

function GiantDragonLetterView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
    end
    return self.m_mgrIns
end

function GiantDragonLetterView:onCleanup()
    self:getMgrIns():getEvent('onMarkBack'):remove(self.onMarkBack,self)
end

function GiantDragonLetterView:onEnter()
end

function GiantDragonLetterView:onExit()
end

function GiantDragonLetterView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function GiantDragonLetterView:onTouchBegan(x, y)
    self.touchedInView = true
    self.touchBeginPos = nil
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchBeginPos = ccp(x, y)
    end
    return true
end

function GiantDragonLetterView:onTouchMoved(x, y)
    -- self.touchedInView = false
end

function GiantDragonLetterView:onTouchEnded(x, y)
    if self.touchedInView then
        local touchEndPos = ccp(x, y)
        if self.touchBeginPos and cc.pGetDistance(self.touchBeginPos, touchEndPos) > 10 then
            local abs_x = math.abs(self.touchBeginPos.x - touchEndPos.x)
            local abs_Y = math.abs(self.touchBeginPos.y - touchEndPos.y)
            if abs_x > abs_Y then
                if touchEndPos.x < self.touchBeginPos.x then
                    local pageIdx = self.m_curPageIdx < 4 and self.m_curPageIdx + 1 or 4
                    self:refreshShowPage(pageIdx)
                else
                    local pageIdx = self.m_curPageIdx > 1 and self.m_curPageIdx - 1 or 1
                    self:refreshShowPage(pageIdx)
                end
            end
        elseif not touchInside(self.ui.m_touchNode, x, y) then 
            self:onClickClose()
        end
    end
end

function GiantDragonLetterView:onCancelClick()
    self:onClickClose()
end

function GiantDragonLetterView:onOkClick(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    self:getMgrIns():reqMarkEnvelop(4)
end

function GiantDragonLetterView:onShareClick(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    local function callback(tblData)
        cclog('GiantDragonAct share success~~~')
	end
	local view = Drequire("game.CommonPopup.CommonShareView"):create(1, self.shareId, nil, callback, "ChristmasGiftBless")
	if view and view:hasAnyShareChannel() then
		PopupViewController:addPopupView(view)
	end
end

function GiantDragonLetterView:onMarkBack()
    local acceptStatus = self:getMgrIns():getCurDataMem('acceptStatus')
    if acceptStatus == '2' then
        self:onClickClose()
        self:getMgrIns():showView()
    end
end

--特殊特效动画在这里添加
function GiantDragonLetterView:initAnimAndParNode( )
    for i = 0, 2 do
        local resName = string.format("QueueGlow_%d", i)
        local particle1 = ParticleController:call("createParticle", resName)
        if particle1 then
            self.ui.m_parNode:addChild(particle1)
            self.ui.m_parNode:setVisible(false)
        end
    end
end

function GiantDragonLetterView:onBtnPage1()
    self:refreshShowPage(2)
end

function GiantDragonLetterView:onBtnPage2()
    self:refreshShowPage(3)
end

function GiantDragonLetterView:onBtnPage3()
    self:refreshShowPage(4)
end

return GiantDragonLetterView