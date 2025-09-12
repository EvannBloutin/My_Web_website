export default Hooks = {
    AutoDismissFlash: {
        mounted() {
            this.timeout = setTimeout(() => {
                this.el.click();
            }, 5000);
        },
        destroyed() {
            if (this.timeout) {
                clearTimeout(this.timeout);
            }
        }
    },
    AutoCarousel: {
        mounted() {
            const carousel = this.el;
            const images = carousel.querySelectorAll('img');
            let idx = 0;
            function show(idx) {
                carousel.style.transform = `translateX(-${idx * 100}%)`;
                document.querySelectorAll('[id^=dot-]').forEach((dot, i) => {
                    dot.classList.toggle('bg-blue-500', i === idx);
                    dot.classList.toggle('bg-gray-300', i !== idx);
                });
            }
            show(idx);
            if (images.length > 1) {
                this.interval = setInterval(() => {
                    idx = (idx + 1) % images.length;
                    show(idx);
                }, 3000);
            }
        },
        destroyed() {
            if (this.interval) {
                clearInterval(this.interval);
            }
        }
    },
    PartnershipsCarousel: {
        mounted() {
            const container = this.el;
            const track = container.querySelector('.partnerships-track');
            const slides = container.querySelectorAll('.partnership-slide');
            const indicators = container.querySelectorAll('.indicator-dot');
            const interval = parseInt(container.dataset.interval) || 4000;
            
            if (slides.length <= 1) return;
            
            let currentIndex = 0;
            
            const updateIndicators = (slideIndex) => {
                indicators.forEach((indicator, i) => {
                    indicator.classList.remove('bg-blue-500', 'bg-gray-300', 'w-3', 'h-3', 'w-4', 'h-4', 'scale-125', 'scale-100');
                    
                    if (i === slideIndex) {
                        indicator.classList.add('bg-blue-500', 'w-3', 'h-3', 'scale-125');
                    } else {
                        indicator.classList.add('bg-gray-300', 'w-3', 'h-3', 'scale-100');
                    }
                });
            };
            
            const goToSlide = (index) => {
                currentIndex = index;
                showSlide(currentIndex);
                startAutoScroll();
            };
            
            const showSlide = (index) => {
                const offset = -index * 100;
                track.style.transform = `translateY(${offset}%)`;
                updateIndicators(index);
            };
            
            const nextSlide = () => {
                currentIndex = (currentIndex + 1) % slides.length;
                showSlide(currentIndex);
            };
            
            showSlide(0);
            
            indicators.forEach((indicator, index) => {
                indicator.addEventListener('click', () => {
                    goToSlide(index);
                });
            });
            
            const startAutoScroll = () => {
                if (this.autoScrollInterval) {
                    clearInterval(this.autoScrollInterval);
                }
                this.autoScrollInterval = setInterval(nextSlide, interval);
            };
            
            const stopAutoScroll = () => {
                if (this.autoScrollInterval) {
                    clearInterval(this.autoScrollInterval);
                    this.autoScrollInterval = null;
                }
            };
            
            startAutoScroll();
            container.addEventListener('mouseenter', () => {
                stopAutoScroll();
            });
            
            container.addEventListener('mouseleave', () => {
                startAutoScroll();
            });
        },
        destroyed() {
            if (this.autoScrollInterval) {
                clearInterval(this.autoScrollInterval);
            }
        }
    },
    PasswordToggle: {
        mounted() {
            this.el.addEventListener('click', () => {
                const element = document.getElementById("password-input");
                const icon = this.el.querySelector('.password-eye-icon');
                const slashIcon = this.el.querySelector('.password-slash-eye-icon');
                if (element.type === "password") {
                    element.type = "text";
                    icon.classList.add("hidden");
                    slashIcon.classList.remove("hidden");
                } else {
                    element.type = "password";
                    icon.classList.remove("hidden");
                    slashIcon.classList.add("hidden");
                }
            })
        }
    },
    TeamSwitcher: {
        mounted() {
            const bdeRadio = document.getElementById('tab-bde');
            const lnbRadio = document.getElementById('tab-lnb');
            const bdeContent = document.getElementById('bde-content');
            const lnbContent = document.getElementById('lnb-content');
            const indicator = document.querySelector('.team-indicator-modern');
            const updateToggle = () => {
                if (bdeRadio.checked) {
                    bdeContent.classList.remove('hidden');
                    lnbContent.classList.add('hidden');
                    indicator.style.transform = 'translateX(0)';
                    indicator.style.background = 'linear-gradient(90deg, #0094D6 60%, #192658 100%)';
                    window.dispatchEvent(new CustomEvent('teamTabChanged', { detail: 'bde' }));
                } else {
                    bdeContent.classList.add('hidden');
                    lnbContent.classList.remove('hidden');
                    indicator.style.transform = 'translateX(100%)';
                    indicator.style.background = 'linear-gradient(90deg, #192658 60%, #0094D6 100%)';
                    window.dispatchEvent(new CustomEvent('teamTabChanged', { detail: 'lnb' }));
                }
            };
            bdeRadio.addEventListener('change', updateToggle);
            lnbRadio.addEventListener('change', updateToggle);
            updateToggle();
        }
    },
    RichTextEditor: {
        mounted() {
            const editor = this.el.querySelector('[contenteditable]');
            const hiddenInput = this.el.querySelector('input[type="hidden"]');
            const toolbar = this.el.querySelector('.border');
            
            const eventData = JSON.parse(this.el.dataset.event || '{}');
            
            const style = document.createElement('style');
            style.textContent = `
                [contenteditable]:empty:before {
                    content: attr(data-placeholder);
                    color: #9ca3af;
                    pointer-events: none;
                }
                [contenteditable]:focus {
                    outline: none;
                }
                .toolbar-button-active {
                    background-color: #3b82f6 !important;
                    color: white !important;
                }
                .event-variable {
                    background-color: #e5e7eb !important;
                    color: #374151 !important;
                    padding: 2px 6px !important;
                    border-radius: 4px !important;
                    font-size: 0.875rem !important;
                    font-weight: 500 !important;
                    margin: 0 2px !important;
                    display: inline-block !important;
                    cursor: default !important;
                    user-select: none !important;
                    border: 1px solid #d1d5db !important;
                }
                .event-variable:hover {
                    background-color: #d1d5db !important;
                }
                .rich-text-image {
                    max-width: 100% !important;
                    height: auto !important;
                    border-radius: 8px !important;
                    margin: 10px 0 !important;
                    display: block !important;
                    box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1) !important;
                }
            `;
            document.head.appendChild(style);

            if (hiddenInput.value) {
                let html = hiddenInput.value;
                
                html = html.replace(/\{@([^}]+)\}/g, (match, variableName) => {
                    if (variableName.startsWith('event.image_')) {
                        const imageUrl = eventData[variableName];
                        if (imageUrl) {
                            return `<img src="${imageUrl}" alt="Image ${variableName.split('_')[1]}" class="rich-text-image" data-variable="${variableName}" style="max-width: 100%; height: auto; border-radius: 8px; margin: 10px 0; display: block; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);">`;
                        }
                    }
                    const displayValue = eventData[variableName] || variableName;
                    return `<span class="event-variable" data-variable="${variableName}" contenteditable="false" style="background-color: #e5e7eb; color: #374151; padding: 2px 6px; border-radius: 4px; font-size: 0.875rem; font-weight: 500; margin: 0 2px; display: inline-block; cursor: default;">${displayValue}</span>`;
                });
                
                editor.innerHTML = html;
            }

            const updateHiddenInput = () => {
                const tempDiv = document.createElement('div');
                tempDiv.innerHTML = editor.innerHTML;
                
                const variableSpans = tempDiv.querySelectorAll('.event-variable');
                variableSpans.forEach(span => {
                    const variable = span.getAttribute('data-variable');
                    const textNode = document.createTextNode(`{@${variable}}`);
                    span.parentNode.replaceChild(textNode, span);
                });
                
                const imageElements = tempDiv.querySelectorAll('img[data-variable]');
                imageElements.forEach(img => {
                    const variable = img.getAttribute('data-variable');
                    const textNode = document.createTextNode(`{@${variable}}`);
                    img.parentNode.replaceChild(textNode, img);
                });
                
                const html = tempDiv.innerHTML;
                console.log('Original HTML:', editor.innerHTML);
                console.log('Converted HTML:', html);
                hiddenInput.value = html;
                hiddenInput.dispatchEvent(new Event('input', { bubbles: true }));
            };

            const updateToolbar = () => {
                const selection = window.getSelection();
                if (selection.rangeCount === 0) return;

                const boldBtn = toolbar.querySelector('[data-format="bold"]');
                const italicBtn = toolbar.querySelector('[data-format="italic"]');
                const underlineBtn = toolbar.querySelector('[data-format="underline"]');
                const fontSizeSelect = toolbar.querySelector('[data-format="fontSize"]');
                const foreColorInput = toolbar.querySelector('[data-format="foreColor"]');

                boldBtn.classList.remove('toolbar-button-active');
                italicBtn.classList.remove('toolbar-button-active');
                underlineBtn.classList.remove('toolbar-button-active');

                if (document.queryCommandState('bold')) {
                    boldBtn.classList.add('toolbar-button-active');
                }
                if (document.queryCommandState('italic')) {
                    italicBtn.classList.add('toolbar-button-active');
                }
                if (document.queryCommandState('underline')) {
                    underlineBtn.classList.add('toolbar-button-active');
                }

                const fontSize = document.queryCommandValue('fontSize');
                if (fontSize && fontSizeSelect) {
                    fontSizeSelect.value = fontSize;
                }

                const foreColor = document.queryCommandValue('foreColor');
                if (foreColor && foreColorInput) {
                    if (foreColor.startsWith('rgb')) {
                        const rgbMatch = foreColor.match(/\d+/g);
                        if (rgbMatch && rgbMatch.length >= 3) {
                            const hex = '#' + rgbMatch.slice(0, 3).map(x => parseInt(x).toString(16).padStart(2, '0')).join('');
                            foreColorInput.value = hex;
                        }
                    } else if (foreColor.startsWith('#')) {
                        foreColorInput.value = foreColor;
                    }
                }
            };

            toolbar.addEventListener('click', (e) => {
                const button = e.target.closest('button[data-format]');
                if (!button) return;
                
                e.preventDefault();
                const format = button.getAttribute('data-format');
                
                editor.focus();
                
                switch (format) {
                    case 'bold':
                        document.execCommand('bold', false, null);
                        break;
                    case 'italic':
                        document.execCommand('italic', false, null);
                        break;
                    case 'underline':
                        document.execCommand('underline', false, null);
                        break;
                }
                
                updateHiddenInput();
                setTimeout(updateToolbar, 10);
            });

            toolbar.addEventListener('change', (e) => {
                const element = e.target;
                const format = element.getAttribute('data-format');
                if (!format) return;
                
                editor.focus();
                
                switch (format) {
                    case 'fontSize':
                        document.execCommand('fontSize', false, element.value);
                        break;
                    case 'foreColor':
                        document.execCommand('foreColor', false, element.value);
                        break;
                    case 'backColor':
                        document.execCommand('backColor', false, element.value);
                        break;
                }
                
                updateHiddenInput();
            });

            editor.addEventListener('mouseup', updateToolbar);
            editor.addEventListener('keyup', updateToolbar);
            editor.addEventListener('selectionchange', updateToolbar);
            document.addEventListener('selectionchange', () => {
                if (document.activeElement === editor) {
                    updateToolbar();
                }
            });

            editor.addEventListener('input', updateHiddenInput);

            this.el.addEventListener('click', (e) => {
                const variableBtn = e.target.closest('button[data-variable]');
                if (!variableBtn) return;
                
                e.preventDefault();
                const variableName = variableBtn.getAttribute('data-variable');
                
                editor.focus();
                
                if (variableName.startsWith('event.image_')) {
                    const imageUrl = eventData[variableName];
                    if (imageUrl) {
                        const img = document.createElement('img');
                        img.src = imageUrl;
                        img.alt = `Image ${variableName.split('_')[1]}`;
                        img.className = 'rich-text-image';
                        img.style.cssText = 'max-width: 100%; height: auto; border-radius: 8px; margin: 10px 0; display: block; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);';
                        img.setAttribute('data-variable', variableName);
                        
                        const selection = window.getSelection();
                        if (selection.rangeCount > 0) {
                            const range = selection.getRangeAt(0);
                            range.deleteContents();
                            range.insertNode(img);
                            
                            const br = document.createElement('br');
                            range.setStartAfter(img);
                            range.insertNode(br);
                            range.setStartAfter(br);
                            range.setEndAfter(br);
                            selection.removeAllRanges();
                            selection.addRange(range);
                        }
                    }
                } else {
                    const variableSpan = document.createElement('span');
                    variableSpan.className = 'event-variable';
                    variableSpan.setAttribute('data-variable', variableName);
                    variableSpan.setAttribute('contenteditable', 'false');
                    variableSpan.style.cssText = 'background-color: #e5e7eb; color: #374151; padding: 2px 6px; border-radius: 4px; font-size: 0.875rem; font-weight: 500; margin: 0 2px; display: inline-block; cursor: default;';
                    
                    const displayValue = eventData[variableName] || variableName;
                    variableSpan.textContent = displayValue;
                    
                    const selection = window.getSelection();
                    if (selection.rangeCount > 0) {
                        const range = selection.getRangeAt(0);
                        range.deleteContents();
                        range.insertNode(variableSpan);
                        
                        range.setStartAfter(variableSpan);
                        range.setEndAfter(variableSpan);
                        selection.removeAllRanges();
                        selection.addRange(range);
                    }
                }
                
                updateHiddenInput();
            });
        }
    },
    Inputfield_Autocomplete: {
		mounted() {
			const input = this.el;
			const suggestionsBox = document.getElementById(`${this.el.id}-suggestions`);
			let currentSuggestions = [];
			let selectedIndex = -1;
			let mouseOverBox = false;
			let suppressBlur = false;

			input.addEventListener("input", (e) => {
				const value = input.value;
				if (value.length < 1) {
					suggestionsBox.classList.add("hidden");
					return;
				}
				this.pushEventTo(`#${this.el.id}-form`, `autocomplete_${this.el.id}`, { term: value });
			});

			input.addEventListener("keydown", (e) => {
				if (suggestionsBox.classList.contains("hidden")) return;
				if (e.key === "ArrowDown") {
					selectedIndex = Math.min(selectedIndex + 1, currentSuggestions.length - 1);
					updateHighlight();
					e.preventDefault();
				} else if (e.key === "ArrowUp") {
					selectedIndex = Math.max(selectedIndex - 1, 0);
					updateHighlight();
					e.preventDefault();
				} else if (e.key === "Enter" && selectedIndex >= 0) {
					selectSuggestion(selectedIndex, true);
					e.preventDefault();
				}
			});

			input.addEventListener("focus", () => {
				if (currentSuggestions.length > 0) {
					suggestionsBox.classList.remove("hidden");
				}
			});

			input.addEventListener("blur", () => {
				setTimeout(() => {
					if (!mouseOverBox && !suppressBlur) suggestionsBox.classList.add("hidden");
					suppressBlur = false;
				}, 150);
			});

			suggestionsBox.addEventListener("mouseenter", () => { mouseOverBox = true; });
			suggestionsBox.addEventListener("mouseleave", () => {
				mouseOverBox = false;
				if (document.activeElement !== input) suggestionsBox.classList.add("hidden");
			});

			document.addEventListener("click", (e) => {
				if (!suggestionsBox.contains(e.target) && e.target !== input) {
					suggestionsBox.classList.add("hidden");
				}
			});

			this.handleEvent(`${this.el.id}_suggestions`, ({ suggestions }) => {
				currentSuggestions = suggestions;
				selectedIndex = -1;
				if (suggestions.length === 0) {
					suggestionsBox.classList.add("hidden");
					return;
				}
				suggestionsBox.innerHTML = suggestions.map((s, i) =>
					`<li class=\"px-4 py-2 cursor-pointer hover:bg-gray-100\" data-index=\"${i}\">${s}</li>`
				).join("");
				suggestionsBox.classList.remove("hidden");
				Array.from(suggestionsBox.children).forEach((li, i) => {
					li.addEventListener("mousedown", (e) => {
						suppressBlur = true;
						selectSuggestion(i, true);
						e.preventDefault();
					});
					li.addEventListener("mouseup", (e) => {
						suggestionsBox.classList.add("hidden");
					});
				});
			});

			function selectSuggestion(i, closeDropdown = false) {
				input.value = currentSuggestions[i];
				if (closeDropdown) {
					suggestionsBox.classList.add("hidden");
					input.blur();
				}
				input.dispatchEvent(new Event("input", { bubbles: true }));
			}
			function updateHighlight() {
				Array.from(suggestionsBox.children).forEach((li, i) => {
					li.classList.toggle("bg-gray-100", i === selectedIndex);
				});
			}
		}
	},
	SearchTypeUpdater: {
		mounted() {
			this.handleEvent("update_search_input", ({ value }) => {
				const input = this.el.querySelector('#type_search');
				if (input) {
					input.value = value;
				}
			});
		},
		updated() {
		}
	}
}
