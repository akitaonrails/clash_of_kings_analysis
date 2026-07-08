
local FactionIns = require("game.NewWorld.FactionController").getInstance()
local FactionBaseView = class('FactionBaseView', function ( ... )
	return PopupBaseView:create()
end)

function FactionBaseView:create(index)
    local view = FactionBaseView.new()
	
    if view:initView() then
        return view
    end
end

function FactionBaseView:ctor(index)
    DynamicResourceController2:call("checkDynamicResource", "NewWorld_face")
    utils.getExtendClass( "Template_ui" ):create(self,"FactionBaseView.ccbi", 1,nil,true,
    {"onClickBtn1","onClickBtn2","onClickBtn3","onClickBtn4","onClickBtn5","onClickBtn6","onClickBtn7","onClickTips"
    ,"onClickOverview","onClickStatus"})
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_contentNode, NODEPOS_X.CENTER)
	CCCommonUtilsForLua:call("adaptIphoneX", self.ui.m_bottomNode, NODEPOS_X.BOTTOM)
    if not FactionIns:checkShowStateView() then
        self.m_firstTimeMark = true
        self:setBtnInfo(1)
    else
        self:setBtnInfo(2)
    end
    self.ui.m_btnOverviewLbl:setString(getLang("52248101"))
    self.ui.m_btnStatusLbl:setString(getLang("4514037"))
end

function FactionBaseView:initView( index )
    return true
end

function FactionBaseView:loadCCB(ccbPath)
    local CustomUtility = Drequire("Editor.CustomUtility")
    local viewSize = self.ui.m_contentNode:getContentSize()
    local nodeCCB = CustomUtility:LoadUi(ccbPath, self.ui, nil, false, 0, {width = viewSize.width, height = viewSize.height})
    self.ui.m_contentNode:addChild(nodeCCB)
    self.ui.m_contentNodeCCB = nodeCCB
end

function FactionBaseView:loadCCBWithNode(ccbPath, baseNode)
    local CustomUtility = Drequire("Editor.CustomUtility")
    local viewSize = baseNode:getContentSize()
    local nodeCCB = CustomUtility:LoadUi(ccbPath, self.ui, nil, false, 0, {width = viewSize.width, height = viewSize.height})
    baseNode:addChild(nodeCCB)
    return nodeCCB
end


function FactionBaseView:onEnter( ... )
    dump("FactionBaseView:onEnter ~~~~~")
end

function FactionBaseView:onExit( ... )
    dump("FactionBaseView:onExit ~~~~~")
end
-- 势力排行榜
function FactionBaseView:onClickBtn1( ... )
    dump("FactionBaseView:onClickBtn1 ~~~~~")
end
-- 个人排行榜
function FactionBaseView:onClickBtn2( ... )
    dump("FactionBaseView:onClickBtn2 ~~~~~")
end
-- 个人任务
function FactionBaseView:onClickBtn3( ... )
    dump("FactionBaseView:onClickBtn3 ~~~~~")
end
-- 科技
function FactionBaseView:onClickBtn4( ... )
    dump("FactionBaseView:onClickBtn4 ~~~~~")
end
-- 古迹列表
function FactionBaseView:onClickBtn5( ... )
    dump("FactionBaseView:onClickBtn5 ~~~~~")
end
-- 商店
function FactionBaseView:onClickBtn6( ... )
    dump("FactionBaseView:onClickBtn6 ~~~~~")
end
-- 战地医疗
function FactionBaseView:onClickBtn7( ... )
    dump("FactionBaseView:onClickBtn7 ~~~~~")
end

function FactionBaseView:onClickTips()

    
	local params = {}
    params.title = getLang("138056")
    params.info = GlobalDataCtr.checkIsGreenServer() and getLang("52248092") or getLang("52248012")
    local view = Drequire("game.NewWorld.FactionInfoView"):create(params)
    PopupViewController:addPopupInView(view)
end

function FactionBaseView:setBtnVisible(index, beShow)
    self.ui["m_baseNode"..index]:setVisible(beShow)
end

function FactionBaseView:setBtnSprite(index, pic)
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pic)
    if sf then
        self.ui["m_btnPic"..index]:setSpriteFrame(sf)
    end
end

function FactionBaseView:onClickOverview()
    self:setBtnInfo(1)
end

function FactionBaseView:onClickStatus()
    self:setBtnInfo(2)
end

function FactionBaseView:setBtnInfo(userChoose)
    local beOverview = userChoose == 1
    self.ui.m_btnOverview:setEnabled(not beOverview)
    self.ui.m_btnStatus:setEnabled(beOverview)

    self.ui.m_contentNode1:setVisible(beOverview)
    self.ui.m_contentNode:setVisible(not beOverview)
    self.ui.m_bottomNode:setVisible(not beOverview)
 
    self.ui.m_btnOverviewSign:setVisible(beOverview)
    self.ui.m_btnStatusSign:setVisible(not beOverview)
    if beOverview then
        self:tryInitOverview()
        self.ui.m_btnStatusLbl:setColor(cc.c3b(255, 228, 138))
        self.ui.m_btnOverviewLbl:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_btnOverviewLbl:setColor(cc.c3b(255, 228, 138))
        self.ui.m_btnStatusLbl:setColor(cc.c3b(255, 255, 255))
        self:checkTriggerWeature()
        gNotifierCenter:trigger("MSG_CHANGE_UI")
    end

    self.m_curSelect = beOverview and 1 or 2
end

function FactionBaseView:checkTriggerWeature()
end

function FactionBaseView:tryInitOverview()
    if not self.m_overviewLayer then
        local viewSize = self.ui.m_contentNode1:getContentSize()
        local layer = Drequire('game.NewWorld.overview.FactionOverviewLayer'):create(viewSize,self.m_firstTimeMark)
        if layer then
            self.ui.m_contentNode1:addChild(layer)
            self.m_overviewLayer = layer
        end
    end
end

return FactionBaseView