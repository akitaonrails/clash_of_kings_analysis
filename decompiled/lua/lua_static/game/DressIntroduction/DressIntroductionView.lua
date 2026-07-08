--图鉴主页
local s_search_height = 68

local SCENE_IMPERIAL = 0
local SCENE_WORLD = 1

local DressIntroductionView = class("DressIntroductionView",
    function()
        return PopupBaseView:create()
    end
)
DressIntroductionView.__index = DressIntroductionView

local function addTestColor(node, color)
    if not color then
     color = 127
    end
    local size = node:getContentSize()
    local layer = cc.LayerColor:create(cc.c4b(color, color, color, 127), size.width, size.height)
    node:addChild(layer, -1)
end

function DressIntroductionView:create()
    dump("DressIntroductionView:create+++")
    local view = DressIntroductionView.new()
    Drequire("game.DressIntroduction.DressIntroductionView_ui"):create(view, 4)
    if view:initView() then
        return view
    end
    return ret
end

function DressIntroductionView:initView()
    dump("DressIntroductionView:initView+++")
    self:setTitleName(getLang("9200248"))
    DressIntroductionController:init()
    self:registerTouchFuncs()
    self.curSelectInfo = {}
    self.curSelectInfo.dtype = 0
    self.curSelectInfo.index = 1
    self.isTipViewShow = nil
    self:handleWorldInDress()
    self:showTipView(true)
    self:initHeadTableView()

    local function cellSizeForTable2( view, idx )
        return self:cellSizeForTable2(view, idx)
    end
    self.ui.m_pTableViewDress:registerScriptHandler(cellSizeForTable2,cc.TABLECELL_SIZE_FOR_INDEX)
    -- addTestColor(self.ui.m_pTableViewDress)
    -- addTestColor(self.ui.m_pNodePro)
    self.ui.m_nowLvLabel:setString(getLang("103010")) --103010=当前积分:
    self.ui.m_iconSprite:setDisplayFrame(CCLoadSprite:call("loadResource", "tujianjifen.png"))
    local sf = CCLoadSprite:call("getSF", "tujianjifen.png")
    if sf == nil then
        self.ui.m_iconSprite:setVisible(false)
    end
    if not DressIntroductionController:isDressBufOpen() then 
        self.ui.m_tipsNode:setVisible(false)
        self.ui.m_infoButton:setVisible(false)
    end

    self.m_searchFunOn = false
    self.m_searchFunOn = CCCommonUtilsForLua:isFunOpenByKey("SearchSkin") 
	if not self.m_searchFunOn then
		self.ui.m_searchNode:setVisible(false)
	else
        self.ui.m_searchNode:setScale(0);
        s_search_height = self.ui.m_searchNode:getContentSize().height;
        self.s_show_search_will = false
        self.s_show_search_now = false
        self.m_searchName = ""
        self.ui.m_pTableViewDress:registerScriptHandler(function(tab) return self:scrollViewDidScroll(tab) end, cc.SCROLLVIEW_SCRIPT_SCROLL)
        self.ui.m_searchNode:setPositionY(self.ui.m_contentNode:getContentSize().height - self.ui.m_searchNode:getContentSize().height/2)
        -- self:createEditBox()
    end
    
    --天空家园
    local iconSpr = CCLoadSprite:createSprite("avatar_skyCity_bg.png")
    local size = iconSpr:getContentSize()
    iconSpr:setPosition(ccp(size.width/2,size.height/2))
    self.ui.m_nodeSkyCityBg:removeAllChildren()
    self.ui.m_nodeSkyCityBg:addChild(iconSpr)
    self.ui.m_nodeSkyCity:setVisible(false)
    return true
end

function DressIntroductionView:handleWorldInDress(  )
    if not CCCommonUtilsForLua:isFunOpenByKey("gallary_new") then
        return
    end
    self:offset_Y(-self.ui.m_imperialTouchNode:getContentSize().height)
    self:call("setModelLayerDisplay", false)

    local handler = ImperialTouchHandler:call("create")
	handler:setAnchorPoint(cc.p(0, 0))
	handler:setContentSize(cc.size(640, 800))
	self.ui.m_imperialTouchNode:addChild(handler)
	self.m_impTouchHandler = handler

    self:toggleToWorldScene(true,{"203323"})
end

function DressIntroductionView:initDressIntrTableView(dtype)
    dump(dtype,"DressIntroductionView:initDressIntrTableView+++")
    local data = DressIntroductionController:getDressTblData(dtype)
    if not data then 
        data={} 
    end
    
    --【Awen】索引
    self.ui.m_btnIndex:setVisible(false)
    if CCCommonUtilsForLua:isFunOpenByKey("skin_mall") and dtype == 0 then
        self.ui.m_btnIndex:setVisible(true)
        if self.v_tag0Data then
            data = self.v_tag0Data
        else
            self.v_tag0Data = data
        end
    end    

    self.dressTblData = data
    local hasCount, total = 0, 0
    -- dump(data, "dress data is+++"..dtype, 10)
    for k,v in pairs(self.dressTblData) do 
        if #v > 0 then
            for k1,v1 in pairs(v) do 
                if self.touchItemInfo and v1.goods_id == self.touchItemInfo.dictInfo.goods_id then 
                    v1.isTouchInside = true
                else
                    v1.isTouchInside = false
                end
                if v1.goods_id then
                    total = total + 1
                end
                if v1.already_dress then 
                    hasCount = hasCount + 1
                end
                v.dressIntroductionView = self
            end
        end
    end
    -- dump(self.dressTblData, "self.dressTblData+++"..dtype, 10)
    if self.m_searchFunOn then
        self:clearSearchList()
    end
    self.ui:setTableViewDataSource("m_pTableViewDress", self:getDressTblData())
    self.ui.m_pTableViewDress:reloadData()
    self.ui.m_labelPro:setString(getLang("9200249",hasCount,total))
    self.ui.m_proMain:setVisible(false)
    self.ui.m_proRight:setVisible(false)
    self.ui.m_proLeft:setVisible(false)
    self:updateProgressBar(hasCount, total)
end

function DressIntroductionView:getDressCount()
    dump("DressIntroductionView:getDressCount+++")
    local hasCount,total = 0, 0
    for k,v in pairs(self.dressTblData) do 
        if #v > 0 then
            for k1,v1 in pairs(v) do 
                if v1.goods_id then
                    total = total + 1
                end
                if v1.already_dress then 
                    hasCount = hasCount + 1
                end
            end
        end
    end
    return hasCount,total
end

function DressIntroductionView:updateScoreProgressBar(curScore, targetScore)
    dump("DressIntroductionView:updateScoreProgressBar+++")
    if not curScore or not targetScore then 
        dump("error:updateScoreProgressBar+++")
        return 
    end
    dump(curScore..","..targetScore)
    self.ui.m_tipsProLabel:setString(curScore.."/"..targetScore)
    if curScore > targetScore then
        curScore = targetScore
    end
    self.ui.m_tipsProSprite:setScaleX(curScore/targetScore)
end

function DressIntroductionView:updateProgressBar(hasCount, total)
    dump("DressIntroductionView:updateProgressBar+++")
    if not hasCount or not total then 
        return 
    end
    local FULL_SCALE = 32.550
    if hasCount > 0 and total > 0 then 
        self.ui.m_proLeft:setVisible(true)
        local scale =  FULL_SCALE * (hasCount/total)
        if scale >= FULL_SCALE then 
            scale = FULL_SCALE
            self.ui.m_proRight:setVisible(true)
        else
            self.ui.m_proRight:setVisible(false)
        end
        self.ui.m_proMain:setScaleX(scale)
        self.ui.m_proMain:setVisible(true)
    end
    self.ui.m_labelPro:setString(getLang("9200249",hasCount,total))
end

function DressIntroductionView:initBottomView()
    if not DressIntroductionController:isDressBufOpen() then 
        return 
    end
    local current = DressIntroductionController.myCurrentScore
    local target = DressIntroductionController.myNextTargetScore
    self:updateScoreProgressBar(current, target)

    local data = {}
    -- dump(DressIntroductionController.myNextTargetBuf,"next+++")
    if DressIntroductionController.myNextTargetBuf then
        if #DressIntroductionController.myNextTargetBuf > 0 then
            for k,v in pairs(DressIntroductionController.myNextTargetBuf) do 
                local pos = #data+1
                data[pos] = {}
                data[pos].isNextTargetBuf = true
                data[pos].bufData = v
                if pos == 1 then 
                    data[pos].isFirstOne = true
                else
                    data[pos].isFirstOne = false
                end
            end
        else
            local pos = #data+1
            data[pos] = {}
            data[pos].isNextTargetBuf = true
            data[pos].isFirstOne = true
            data[pos].bufData = ""
        end
        local pos = #data+1
        data[pos] = {}
        data[pos].isNextTargetBuf = true
        data[pos].isEmptyLine = true
    end

    local dataSize = #data+1
    if DressIntroductionController.myCurrentTotalBufs then
        for k,v in pairs(DressIntroductionController.myCurrentTotalBufs) do 
            local pos = #data+1
            data[pos] = {}
            data[pos].isTotalBuf = true
            data[pos].bufData = v
            if pos == dataSize then 
                data[pos].isFirstOne = true
            else
                data[pos].isFirstOne = false
            end
        end
    end
    self.ui:setTableViewDataSource("m_tipsTableView", data)
end

function DressIntroductionView:onDressIntroductionDataBack()
    dump("DressIntroductionView:onDressIntroductionDataBack+++")
    self:initDressIntrTableView(self.curSelectInfo.dtype)
    self:initBottomView()
end

function DressIntroductionView:onDressIntroductionCellRefresh(dictInfo)
    dump("DressIntroductionView:onDressIntroductionCellRefresh+++")
    if not dictInfo then 
        return
    end
    local tblInfo = dictToLuaTable(dictInfo)
    if not tblInfo then 
        return 
    end
    self.touchItemInfo = tblInfo
    dump(tblInfo,"touchItemInfo+++")
    self:initDressIntrTableView(self.curSelectInfo.dtype)
end

function DressIntroductionView:onEnter()
    UIComponent:call("showPopupView", 4)
    registerScriptObserver(self, self.onDressIntroductionDataBack, DressIntroductionController.msgDataBack)
    registerScriptObserver(self, self.onDressIntroductionCellRefresh, "DressIntroductionCell_Refresh_Cell")
    registerScriptObserver(self, self.onRefreshToolData, LightDressItemCmdDataBack)
    DressIntroductionController:pullDressIntrData()
end

function DressIntroductionView:onRefreshToolData( param )
    dump(param,"DressIntroductionView:onRefreshToolData+++")
    local function lightItem( itemId )
        -- dump({itemId, self.dressTblData}, "lightItem+++")
        for k,v in pairs(self.dressTblData) do 
            if #v > 0 then
                for k1,v1 in pairs(v) do 
                    if v1.goods_id == itemId then
                        -- dump("find itemId+++")
                        v1.can_dress = false
                        v1.already_dress = true
                        return true
                    end
                end
            end
        end
    end

    self:initBottomView()
    if self.isWaitToolDataChanged and self.reqDressIntroductionCell then
        dump("isWaitToolDataChanged+++")
        local itemId = nil
        if param then 
            itemId = param:getValue()
            dump(itemId,"itemId+++")
            if itemId then 
                local suc = lightItem(tostring(itemId))
                if suc then
                    local hasCount,total = self:getDressCount()
                    self:updateProgressBar(hasCount,total)
                    self.reqDressIntroductionCell:lightItem(tostring(itemId))
                    self.isWaitToolDataChanged = false
                    self.reqDressIntroductionCell = nil
                    return
                end
            end
        end
        DressIntroductionController:pullDressIntrData()
    end
end

function DressIntroductionView:onExit()
    unregisterScriptObserver(self, DressIntroductionController.msgDataBack)
    unregisterScriptObserver(self, "DressIntroductionCell_Refresh_Cell")
    unregisterScriptObserver(self, LightDressItemCmdDataBack)
end

function DressIntroductionView:onTouchBegan(x, y)
    dump("DressIntroductionView:onTouchBegan+++")
    self.startTouchPt = cc.p(x, y)
    self.viewTouched = true
    self.tipsBtnTouched = false
    if touchInside(self.ui.m_tipsTouchNode, x, y) then 
        self.tipsBtnTouched = true
    else
        -- self:showTipView(false)
    end
    return true
end

function DressIntroductionView:onTouchMoved(x, y)
    dump("DressIntroductionView:onTouchMoved+++")
    if self.startTouchPt and ccpSquareDistance(self.startTouchPt, cc.p(x, y)) > 10 then
        self.viewTouched = nil
    end
end

function DressIntroductionView:onTouchEnded(x, y)
    dump("DressIntroductionView:onTouchEnded+++")
    if self.tipsBtnTouched and touchInside(self.ui.m_tipsTouchNode, x, y) then 
        self.tipsBtnTouched = false
        self.isTipViewShow = not self.isTipViewShow
        self:showTipView(self.isTipViewShow)
        return 
    end
     
    if touchInside(self.ui.m_pNodeBotTouchArea, x, y) then 
        return 
    end
    
    if self.m_isChangingScene then
		return
	end
    local oldTouchItemInfo = self.touchItemInfo
    if self.viewTouched then 
        if self.touchCell then 
            local touchItemIdx = self.touchCell.cellIdx
            self.touchItemInfo = {
                touchIndex=self.touchCell.touchItemIndex,
                dictInfo=self.touchCell.info[self.touchCell.touchItemIndex]
            }
            if not self.touchItemInfo.dictInfo then 
                self.touchItemInfo = oldTouchItemInfo
                return
            end
            
            if self.oldTouchItemInfo and self.oldTouchItemInfo.dictInfo.goods_id == self.touchItemInfo.dictInfo.goods_id then
                self.touchItemInfo = nil
                self.touchCell = nil
            end

            local perv_off = nil
            if self.touchItemInfo then
               

               

                local curInfo = {}
                curInfo.dtype = tonumber(self.touchItemInfo.dictInfo.type) 

                local oldInfo = {}
                oldInfo.dtype = 0

                if self.oldTouchItemInfo then 
                    oldInfo.dtype =  tonumber(self.oldTouchItemInfo.dictInfo.type)
                end 
               
                if self.curSelectInfo.dtype ~= DressIntroductionController.dressType_SkyCity_Skin then 
                    
                    if self.oldTouchItemInfo and  tonumber(self.oldTouchItemInfo.dictInfo.type) == DressIntroductionController.dressType_SkyCity_Skin then 
                    else 
                        self:updateScecne(curInfo,oldInfo)
                    end 
                  
                end 

                self:showAvatarByItemId(self.touchItemInfo.dictInfo)
                perv_off = self.ui.m_pTableViewDress:getContentOffset().y
                self.m_no_open_detail_y = perv_off
            else
                perv_off = self.m_no_open_detail_y
                self.ui.m_pNodeSkyCityIcon:removeAllChildren()
                local bgSpr = CCLoadSprite:createSprite("SC_IC_bg.png")
                bgSpr:setScale(0.2)
                self.ui.m_pNodeSkyCityIcon:addChild(bgSpr)
            end
            
            if not self.m_searchList then
                self:initDressIntrTableView(self.curSelectInfo.dtype)
            else
                self:onClickAutoCell()
            end
            self:setTableLookAt(perv_off,not not self.touchItemInfo,touchItemIdx)
        end
        self.viewTouched = false
        self.oldTouchItemInfo = self.touchItemInfo
    end
end

function DressIntroductionView:setTableLookAt( perv_off, open_detail,touchItemIdx )
    local num = #(self.dressTblData or {})
    if num < 5 then
        return
    end
    local off_flag = open_detail
    if self.m_prev_opendetail == open_detail then
        off_flag = false
    end
    self.m_prev_opendetail = open_detail
    local t_len = self.ui.m_pTableViewDress:getContentSize().height
    local view_h = self.ui.m_pTableViewDress:getViewSize().height
    local s_y = view_h - t_len
    local dh = touchItemIdx == 0 and 276 or 270
    local d_y = off_flag and -dh or 0
    local ty = math.numInRange(perv_off + d_y,s_y + d_y,0)
    self.ui.m_pTableViewDress:setContentOffset(cc.p(0,ty))
end

function DressIntroductionView:showTipView( show )
    if show then 
        self.ui.m_moveNode:setPositionY(0)
    else
        local yOffset = -270
        if CCCommonUtilsForLua:call("checkBeIphoneX") then
            yOffset = -220
        end
        self.ui.m_moveNode:setPositionY(yOffset)
    end
    self.isTipViewShow = show
    self.ui.m_tipsArrSprite:setFlipY(not show)

    local offset = self.ui.m_pTableViewDress:getContentOffset()
    local minPos1 = self.ui.m_pTableViewDress:minContainerOffset()

    local tSize = self.ui.m_contentNode:getContentSize()
    if self.isTipViewShow then
        self.ui.m_pTableViewDress:setPositionY(300)
        tSize.height = tSize.height - 300
    else
        self.ui.m_pTableViewDress:setPositionY(0)
    end
    self.m_listSize = cc.size(tSize.width, tSize.height)
    local height = 0
    if self.ui.m_searchNode:getScaleY() >= 1 and self.m_searchFunOn then
        tSize.height = tSize.height - s_search_height
    end
    self.ui.m_pTableViewDress:setViewSize(tSize)

    self.ui.m_pTableViewDress:reloadData()
    local minPos2 = self.ui.m_pTableViewDress:minContainerOffset()
    if offset.y == 0 then
        offset.y = 0
    else
        offset.y = offset.y + minPos2.y - minPos1.y
    end
    self.ui.m_pTableViewDress:setContentOffset(offset)

end

function DressIntroductionView:onInfoButtonClick()
    local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9200288") --9200288=装扮图鉴说明...
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function DressIntroductionView:onTipsInfoButtonClick()
    local view = Drequire("game.DressIntroduction.DressIntroductionRewardView"):create()
    PopupViewController:addPopupView(view)
end

-- 点击索引按钮
function DressIntroductionView:onClickBtnIndex()
    local view = Drequire("game.avatar.AvataStoreIndexView").create(self, 3)
    PopupViewController:call("addPopupView", view)
end

function DressIntroductionView:initHeadTableView()
    dump("DressIntroductionView:initHeadTableView+++")
    local ctrlTbl = DressIntroductionController:getHeaderTblData()
    self.curLayer = nil
    self.ctrlTbl = ctrlTbl
    for i, data in pairs(self.ctrlTbl) do
        data.index = i
        data.beSelect = false
    end

    dump(self.ctrlTbl, "self.headTbl is+++: ")
    self.ui:setTableViewDataSource("m_iconListTableView", self.ctrlTbl)

    local cell = self.ui.m_iconListTableView:cellAtIndex(self.curSelectInfo.dtype)
    if cell then
        self:tableCellTouched(self.ui.m_iconListTableView, cell)
    end
end

function DressIntroductionView:tableCellTouched(tab, cell)
    dump("DressIntroductionView:tableCellTouched+++")
    self.touchCell = nil
    if tab == self.ui.m_iconListTableView then 
        local curInfo = cell:getDataInfo()
        if not curInfo or curInfo.beSelect then
            return
        end

        if self.m_isChangingScene then 
            return
        end 
        -- dump(curInfo,"curInfo+++")
        -- dump(self.ctrlTbl,"self.ctrlTbl+++")
        self.touchItemInfo = nil
        local curSelectIndex = self.curSelectInfo.index
        if curSelectIndex and self.ctrlTbl[curSelectIndex] then
            local oldCell = tab:cellAtIndex(curSelectIndex - 1)
            self.ctrlTbl[curSelectIndex].beSelect = false
            if oldCell then
                -- dump("reset oldCell+++")
                oldCell:setSelectState(false)
            end
        end    
        cell:setSelectState(true)

        self:updateScecne(curInfo,self.curSelectInfo)
        self.curSelectInfo = curInfo
       
        self:initDressIntrTableView(self.curSelectInfo.dtype)
    elseif tab == self.ui.m_pTableViewDress then
        self.touchCell = cell
    end
end


function DressIntroductionView:cellSizeForTable2(table,index)
    -- dump("DressIntroductionView:cellSizeForTable+++ "..index)
    local width,height = 606,150
    local data = self:getDressTblData()
    if data and data[index+1] and self.touchItemInfo then 
        local touchIndex = tonumber(self.touchItemInfo.touchIndex)
        if touchIndex and data[index+1][touchIndex] then 
            -- dump("self.dressTblData[index+1]",self.dressTblData[index+1])
            -- dump("self.touchItemInfo",self.touchItemInfo)
            if data[index+1][touchIndex].goods_id == self.touchItemInfo.dictInfo.goods_id then
                -- dump(self.touchItemInfo,"change to big cell size+++")
                return 606,420
            end
        end
    end
    return width, height
end

function DressIntroductionView:offset_Y( off_y )
    local r = {
        self.ui.m_splitline1,
        self.ui.m_nodePro,
        self.ui.m_headRoot,
        self.ui.m_contentNode,
    }

    for _,v in ipairs(r) do
        v:setPositionY(v:getPositionY() + off_y)
    end

    self.ui.m_mainBg:setPositionY(self.ui.m_mainBg:getPositionY() + off_y - 85  )

    local ts = self.ui.m_contentNode:getContentSize()
    self.ui.m_contentNode:setContentSize(cc.size(ts.width,ts.height + off_y))
end


--这个玩意老恶心了 不知道谁想的需求
function DressIntroductionView:updateScecne(curInfo,oldInfo)
    
    if self.m_isChangingScene then
		return
	end

    if curInfo.dtype == 0 and oldInfo.dtype == 0 then
        return
    end
    self.ui.m_nodeCloud:removeAllChildren()

    self.ui.m_pNodeSkyCityIcon:removeAllChildren()
    local  isPlay = 0 -- 0 不播放 1 进入 2 离开 
    if  curInfo.dtype == DressIntroductionController.dressType_SkyCity_Skin
    and  oldInfo.dtype ~= curInfo.dtype then  --进入换岛UI
       isPlay = 1 
    elseif oldInfo.dtype == DressIntroductionController.dressType_SkyCity_Skin
    and  oldInfo.dtype ~= curInfo.dtype then --离开换岛UI
       -- self:toggleToWorldScene(true,{"203323"})
       isPlay = 2
    end 
     
    local function addCloudAndFadeIn(  )
		local winsize = cc.Director:getInstance():getIFWinSize()
		local aniNode = CCBReaderLoad("CloudLua", cc.CCBProxy:create(), self)
		aniNode:setPosition(winsize.width * 0.5, winsize.height * 0.5)
		self.ui.m_nodeCloud:addChild(aniNode)
		local animationManager = ccb["cloud"]["mAnimationManager"]
		animationManager:runAnimationsForSequenceNamed("FadeIn")
	end

	

	local function switchScene(  )

        self.ui.m_nodeWorld:setVisible(isPlay == 2)
        self.ui.m_nodeSkyCity:setVisible(isPlay == 1)

		local bgSpr = CCLoadSprite:createSprite("SC_IC_bg.png")
		bgSpr:setScale(0.2)
		self.ui.m_pNodeSkyCityIcon:addChild(bgSpr)

	end

	local function removeWorld(  )
		self.ui.m_nodeWorld:removeAllChildren()
	end

	local function cloudeFadeOut(  )
		ccb["cloud"]["mAnimationManager"]:runAnimationsForSequenceNamed("FadeOut")
	end

	local function removeCloud(  )
		self.ui.m_nodeCloud:removeAllChildren()
		self.m_isChangingScene = false
	end

    if isPlay > 0  then 
        self.m_isChangingScene = true
        local sequence = cc.Sequence:create(cc.CallFunc:create(addCloudAndFadeIn), 
		cc.DelayTime:create(10 * 0.17),
		cc.CallFunc:create(switchScene),
		cc.CallFunc:create(cloudeFadeOut),
		cc.DelayTime:create(0.17),
		cc.DelayTime:create(0.17),
		cc.CallFunc:create(removeCloud)
		)
	    self:runAction(sequence)

    end 
end 

function DressIntroductionView:toggleToWorldScene( toWorld, itemIds )
	if self.m_isChangingScene then
		return
	end

	self.ui.m_nodeCloud:removeAllChildren()
	
	local function addCloudAndFadeIn(  )
		local winsize = cc.Director:getInstance():getIFWinSize()
		local aniNode = CCBReaderLoad("CloudLua", cc.CCBProxy:create(), self)
		aniNode:setPosition(winsize.width * 0.5, winsize.height * 0.5)
		self.ui.m_nodeCloud:addChild(aniNode)
		local animationManager = ccb["cloud"]["mAnimationManager"]
		animationManager:runAnimationsForSequenceNamed("FadeIn")
	end

	local function addWorld(  )
        local arr = CCArray:create()
        for _,v in ipairs(itemIds) do
            arr:addObject(CCInteger:create(tonumber(v)))
        end
		local world = VirtualWorld:call("createForLua", arr)
		if nil ~= world then
			world:call("showLensStretching", 0.8, 0)
			world:setPositionY(-480)
			self.ui.m_nodeWorld:addChild(world)
		end
	end

	local function switchScene(  )
		if self.scene == SCENE_IMPERIAL then
			self.scene = SCENE_WORLD 
			self.m_impTouchHandler:call("setASCENE", SCENE_WORLD)
		else
			self.scene = SCENE_IMPERIAL
			self.m_impTouchHandler:call("setASCENE", SCENE_IMPERIAL)
		end
	end

	local function removeWorld(  )
		self.ui.m_nodeWorld:removeAllChildren()
	end

	local function cloudeFadeOut(  )
		ccb["cloud"]["mAnimationManager"]:runAnimationsForSequenceNamed("FadeOut")
	end

	local function removeCloud(  )
		self.ui.m_nodeCloud:removeAllChildren()
		self.m_isChangingScene = false
	end

	self.m_isChangingScene = true

    local worldChange = toWorld and cc.CallFunc:create(addWorld) or cc.CallFunc:create(removeWorld)
    self.m_toWorldStatus = toWorld

	local sequence = cc.Sequence:create(cc.CallFunc:create(addCloudAndFadeIn), 
		cc.DelayTime:create(10 * 0.17),
		worldChange,
		cc.CallFunc:create(switchScene),
		cc.CallFunc:create(cloudeFadeOut),
		cc.DelayTime:create(0.17),
		cc.DelayTime:create(0.17),
		cc.CallFunc:create(removeCloud)
		)
	self:runAction(sequence)
end


function DressIntroductionView:getSkyCityName( itemId  )
	local ainfo = AvatarController:call("getAvatarInfoByGoodsId", tonumber(itemId))
    if ainfo  and tonumber(itemId) > AvatarType_MAX then
		local statusId = ainfo:call("getStatusId")
		--"Sky_CarnivalIsland_face|-13|0" overlap="2"
		local res = CCCommonUtilsForLua:call("getPropById", tostring(statusId), "effectart") 
		local str = CCCommonUtilsForLua:call("getPropById", tostring(statusId), "addPic") 

		CCLoadSprite:call("loadDynamicResourceByName",res)

		if str ~= "" then 
			local arr = string.split(str, "|")
			return arr[1]..".png"
		end 
	else 
		return "SC_IC_bg.png"
	end
	return "SC_IC_bg.png"
end 

function DressIntroductionView:showAvatarByItemId( dictInfo )
    if table.isNilOrEmpty(dictInfo) then return end
    if tonumber(dictInfo.type) == DressIntroductionController.dressType_HeadFrame then
        return
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("gallary_new") then
        return
    end
    
    local itemId = dictInfo.goods_id

    self.m_res_downloaders = self.m_res_downloaders or {}
    local res_der = self.m_res_downloaders[itemId]
    if not res_der then
        res_der = utils.getExtendClass("avatarResDownloader",true):create({id_type="goods",id=itemId},function (  )
            local _ainfo = AvatarController:call("getAvatarInfoByGoodsId", tonumber(itemId))
 
            if _ainfo and not _ainfo:call("isResOk") then
                if utils.isAppVersionBigThan('5.28') or true then
                    _ainfo:call("setResStatus",0)
                else
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang('102998','5.28'))
                    return
                end
            end
            if not _ainfo then 
                return
            end 
            local atype = tonumber(_ainfo:call('getAvatarType'))
            if atype == AvatarType_SkyCity_Skin then
                self.ui.m_pNodeSkyCityIcon:removeAllChildren()
                local name = self:getSkyCityName(itemId)
                local bgSpr = CCLoadSprite:createSprite(name)
                bgSpr:setScale(0.2)
                self.ui.m_pNodeSkyCityIcon:addChild(bgSpr)
            else 
                CCSafeNotificationCenter:call("postNotification", "MSG_TMP_SKIN_CHANGE", CCString:create(tostring(itemId)))
            end 
           
        end)
        self.m_res_downloaders[itemId] = res_der
        self:addChild(res_der)
    end
    res_der:checkRes()
end

------------------------------------- 搜索功能 ------------------------------

function DressIntroductionView:showSearchNode()
	self.ui.m_searchNode:setScale(1)
    
    local listSize = self.m_listSize
    self.ui.m_pTableViewDress:setViewSize(cc.size(listSize.width, listSize.height - s_search_height))
    self.ui.m_pTableViewDress:updateInset()
    
    self.s_show_search_now = true
    if self.m_editBox == nil then
		self:createEditBox()
	end
end

function DressIntroductionView:hideSearchNode()
	local scale = cc.ScaleTo:create(0.05, 0.0)
    self.ui.m_searchNode:stopAllActions()
    self.ui.m_searchNode:runAction(scale)
       
    local listSize = self.m_listSize
    self.ui.m_pTableViewDress:setViewSize(listSize)
    self.ui.m_pTableViewDress:updateInset()
    self.ui.m_pTableViewDress:getContainer():setPosition(self.ui.m_pTableViewDress:minContainerOffset())
    
    self.s_show_search_now = false
    if self.m_editBox ~= nil then
		self.m_editBox:removeFromParent()
		self.m_editBox = nil
	end
end

function DressIntroductionView:scrollViewDidScroll(view)
    if not self.m_searchFunOn then
        return
    end
    local minOffset = view:minContainerOffset()
    local offset = view:getContentOffset()
    local sub = minOffset.y - offset.y
    sub = (sub > 0 and {sub} or {0})[1]
    local scale = sub / s_search_height
   
    if sub > 0 and view:isDragging() then
        self.s_show_search_will = true
        
        if not self.s_show_search_now then
            local scale = sub / s_search_height
            scale = scale < 1 and scale or 1
            self.ui.m_searchNode:setScale(scale)
		end
    end
    
    if self.s_show_search_will and not view:isDragging() and sub >= s_search_height then
        self:showSearchNode()
        self.s_show_search_will = false
    elseif self.s_show_search_will and not view:isDragging() and sub < s_search_height then
        self.s_show_search_now = false
        self.ui.m_searchNode:setScale(scale)
        if sub < 6 then
            self:hideSearchNode()
            self.s_show_search_will = false
		end
    end
end

function DressIntroductionView:onClickSearch()
	self.s_search_clicked = true
	if self.m_editBox:getText() == "" or self.m_searchName == self.m_editBox:getText() then
		return
	end
	self.m_searchName = self.m_editBox:getText()
    self:setSearchList()
    if #self.m_searchList <= 0 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9901103"))
	end
    self.ui:setTableViewDataSource("m_pTableViewDress", self:getDressTblData())
end

function DressIntroductionView:onClickClear()
	local reset = true
	if self.m_searchName == "" then
		reset = false
	end
	self.m_searchName = ""
	self.m_editBox:setText("")
	self.m_searchList = nil
	if reset then
        self.ui:setTableViewDataSource("m_pTableViewDress", self:getDressTblData())
	end
end

function DressIntroductionView:clearSearchList()
	self.m_searchName = ""
	self.m_searchList = nil
end

function DressIntroductionView:createEditBox()
    if self.m_editBox then
        return
    end
	local editSize = self.ui.m_editNode:getContentSize()
    editSize = cc.size(editSize.width, editSize.height*2/3)
	-- self.m_editBox = InputFieldMultiLine:call("create", editSize, "", 18)
	-- self.m_editBox:call("setOnlySingleLine", true)
	-- self.m_editBox:call("setLineNumber", 1)
	-- self.m_editBox:call("setAddH", 5)
	-- self.m_editBox:call("setMoveFlag", true)
    -- self.m_editBox:call("setcalCharLen", true)
	-- self.m_editBox:call("setPlaceHolder", getLang("690071"))
	-- self.m_editBox:call("setMaxChars", 68)
	-- self.m_editBox:call("setFontColor", cc.c3b(255, 255, 255))
	-- tolua.cast(self.m_editBox, "cc.Node"):setPosition(ccp(0, 10))
	-- self.ui.m_editNode:addChild(self.m_editBox)

    local img = CCLoadSprite:call("createScale9Sprite", "BG_tongyongtouming.png")  
	img:setAnchorPoint(0.5, 0.5)
	self.m_editBox = cc.EditBox:create(editSize, img)  --输入框尺寸，背景图片
	self.m_editBox:setAnchorPoint(cc.p(0,0))
    self.m_editBox:setPositionY(editSize.height/5)
	self.m_editBox:setFontSize(18)
	self.m_editBox:setFontColor(cc.c3b(255,255,255))
	self.m_editBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE) --输入键盘返回类型，done，send，go等
	self.m_editBox:setInputMode(cc.EDITBOX_INPUT_MODE_ANY) 
	self.m_editBox:setPlaceHolder(getLang("690071"))
	self.ui.m_editNode:addChild(self.m_editBox)
end

function DressIntroductionView:setSearchList()
    if not self.m_searchName or self.m_searchName == "" then
        return
    end

	local data = self.dressTblData
	local list = {}
    local rowData = nil
	for i=1, #data do
        if not rowData then
            rowData = {}
        end
        local temp = data[i]
        for j=1,4 do
            local item = temp[j]
            if item then
                item.isTouchInside = false
                if item then
                    local name = getLang(item.dialog_id)
                    if string.match(name, self.m_searchName) then
                        table.insert(rowData, item)
                    end
                end
            end
            if #rowData >= 4 then
                rowData.dressIntroductionView = self
                table.insert(list, rowData)
                rowData = {}
            end
        end
        if i == #data and #rowData < 4 and #rowData > 0  then
            table.insert(list, rowData)
        end
	end
	self.m_searchList = list
    self.touchItemInfo = null
end

function DressIntroductionView:getDressTblData()
	if self.m_searchList then
        return self.m_searchList
    end
    return self.dressTblData
end

function DressIntroductionView:onClickAutoCell()
	for k,v in pairs(self.m_searchList) do 
        if #v > 0 then
            for k1,v1 in pairs(v) do 
                if self.touchItemInfo and v1.goods_id == self.touchItemInfo.dictInfo.goods_id then 
                    v1.isTouchInside = true
                else
                    v1.isTouchInside = false
                end
            end
        end
    end
    self.ui:setTableViewDataSource("m_pTableViewDress", self.m_searchList)
end

return DressIntroductionView

